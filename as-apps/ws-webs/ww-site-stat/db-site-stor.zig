// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Per-site SQLite state: build rows, translation hashes
// Flo: open (busy timeout, rollback journal, synchronous FULL) > migrate by PRAGMA user_version > prep/bind/step helpers > close ; openRead never creates or migrates
// I/O: db file path (absolute), SQL text, bound values > Db / Stmt handles; errors as DbErro
// ===================================================================
pub const std = @import("std");
pub const sq = @import("db-sqli-bind.zig");
pub const c = sq.c;
pub const DbErro = error{ DbOpen, DbExec, DbPrep, DbStep, DbBusy, DbNewer, DbDup };
pub const MIGR = [_][:0]const u8{
\\CREATE TABLE build_file(dir TEXT NOT NULL, host INTEGER NOT NULL, rel TEXT NOT NULL, sha TEXT NOT NULL, size INTEGER NOT NULL, step TEXT NOT NULL, PRIMARY KEY(dir, host, rel)) STRICT;
\\CREATE TABLE build_log(id INTEGER PRIMARY KEY, ts INTEGER NOT NULL, run_id TEXT NOT NULL, dir TEXT NOT NULL, files INTEGER NOT NULL, written INTEGER NOT NULL, trashed INTEGER NOT NULL, ok INTEGER NOT NULL, msg TEXT NOT NULL) STRICT;
\\CREATE TABLE trn_state(key TEXT PRIMARY KEY, src TEXT NOT NULL, out TEXT NOT NULL, ts INTEGER NOT NULL) STRICT;
\\CREATE TABLE deploy_log(id INTEGER PRIMARY KEY, idem TEXT NOT NULL UNIQUE, ts INTEGER NOT NULL, run_id TEXT NOT NULL, target TEXT NOT NULL, branch TEXT NOT NULL, prod INTEGER NOT NULL, state TEXT NOT NULL, url TEXT NOT NULL, note TEXT NOT NULL) STRICT;
,
\\CREATE TABLE domain_move(id INTEGER PRIMARY KEY, ts INTEGER NOT NULL, old TEXT NOT NULL, new TEXT NOT NULL, stub TEXT NOT NULL, state TEXT NOT NULL) STRICT;
,
};
pub const SCHEMA_VERSION: i64 = MIGR.len;
pub const Stmt = struct {
s: *c.sqlite3_stmt,
pub fn text(self: Stmt, idx: c_int, v: []const u8) void {
const raw = std.c.malloc(v.len + 1) orelse return;
const buf: [*]u8 = @ptrCast(raw);
@memcpy(buf[0..v.len], v);
buf[v.len] = 0;
_ = c.sqlite3_bind_text(self.s, idx, @ptrCast(buf), @intCast(v.len), @ptrCast(&std.c.free));
}
pub fn int(self: Stmt, idx: c_int, v: i64) void {
_ = c.sqlite3_bind_int64(self.s, idx, v);
}
pub fn step(self: Stmt) DbErro!bool {
const rc = c.sqlite3_step(self.s);
if (rc == c.SQLITE_ROW) return true;
if (rc == c.SQLITE_DONE) return false;
if (rc == c.SQLITE_BUSY) return DbErro.DbBusy;
if (rc == c.SQLITE_CONSTRAINT) {
const ext = c.sqlite3_extended_errcode(c.sqlite3_db_handle(self.s));
if (ext == c.SQLITE_CONSTRAINT_UNIQUE or ext == c.SQLITE_CONSTRAINT_PRIMARYKEY) return DbErro.DbDup;
}
return DbErro.DbStep;
}
pub fn reset(self: Stmt) void {
_ = c.sqlite3_reset(self.s);
_ = c.sqlite3_clear_bindings(self.s);
}
pub fn col(self: Stmt, idx: c_int) []const u8 {
const raw = c.sqlite3_column_text(self.s, idx);
if (raw == null) return "";
return std.mem.span(@as([*:0]const u8, @ptrCast(raw)));
}
pub fn colDup(self: Stmt, a: std.mem.Allocator, idx: c_int) ![]const u8 {
return a.dupe(u8, self.col(idx));
}
pub fn colInt(self: Stmt, idx: c_int) i64 {
return c.sqlite3_column_int64(self.s, idx);
}
pub fn done(self: Stmt) void {
_ = c.sqlite3_finalize(self.s);
}
};
pub const Db = struct {
h: *c.sqlite3,
pub fn open(path: [:0]const u8) DbErro!Db {
var h: ?*c.sqlite3 = null;
if (c.sqlite3_open_v2(path.ptr, &h, c.SQLITE_OPEN_READWRITE | c.SQLITE_OPEN_CREATE, null) != c.SQLITE_OK) {
if (h) |x| _ = c.sqlite3_close(x);
return DbErro.DbOpen;
}
const db = Db{ .h = h.? };
errdefer db.close();
try db.exec("PRAGMA busy_timeout=5000; PRAGMA journal_mode=DELETE; PRAGMA synchronous=FULL;");
try db.migrate();
return db;
}
pub fn openRead(path: [:0]const u8) DbErro!Db {
var h: ?*c.sqlite3 = null;
if (c.sqlite3_open_v2(path.ptr, &h, c.SQLITE_OPEN_READONLY, null) != c.SQLITE_OK) {
if (h) |x| _ = c.sqlite3_close(x);
return DbErro.DbOpen;
}
const db = Db{ .h = h.? };
errdefer db.close();
try db.exec("PRAGMA busy_timeout=5000;");
if (try db.userVersion() > SCHEMA_VERSION) return DbErro.DbNewer;
return db;
}
pub fn close(self: Db) void {
_ = c.sqlite3_close(self.h);
}
pub fn exec(self: Db, sql: [:0]const u8) DbErro!void {
if (c.sqlite3_exec(self.h, sql.ptr, null, null, null) != c.SQLITE_OK) return DbErro.DbExec;
}
pub fn prep(self: Db, sql: [:0]const u8) DbErro!Stmt {
var s: ?*c.sqlite3_stmt = null;
if (c.sqlite3_prepare_v2(self.h, sql.ptr, -1, &s, null) != c.SQLITE_OK) return DbErro.DbPrep;
return .{ .s = s.? };
}
pub fn changes(self: Db) i64 {
return c.sqlite3_changes(self.h);
}
pub fn userVersion(self: Db) DbErro!i64 {
const st = try self.prep("PRAGMA user_version");
defer st.done();
if (!try st.step()) return DbErro.DbStep;
return st.colInt(0);
}
pub fn scalar(self: Db, sql: [:0]const u8) DbErro!i64 {
const st = try self.prep(sql);
defer st.done();
if (!try st.step()) return 0;
return st.colInt(0);
}
fn migrate(self: Db) DbErro!void {
var ver = try self.userVersion();
if (ver > SCHEMA_VERSION) return DbErro.DbNewer;
while (ver < SCHEMA_VERSION) : (ver += 1) {
try self.exec("BEGIN");
errdefer self.exec("ROLLBACK") catch {};
try self.exec(MIGR[@intCast(ver)]);
var buf: [48]u8 = undefined;
const pv = std.fmt.bufPrintSentinel(&buf, "PRAGMA user_version={d}", .{ver + 1}, 0) catch return DbErro.DbExec;
try self.exec(pv);
try self.exec("COMMIT");
}
}
};
pub fn pathOf(a: std.mem.Allocator, root: []const u8, id: []const u8) ![:0]const u8 {
const p = try std.fs.path.join(a, &.{ root, ".cache", id, "state.db" });
return a.dupeSentinel(u8, p, 0);
}
pub fn openSite(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8) !Db {
const p = try pathOf(a, root, id);
try std.Io.Dir.cwd().createDirPath(io, std.fs.path.dirname(p).?);
return Db.open(p);
}
pub fn peekSite(a: std.mem.Allocator, root: []const u8, id: []const u8) !?Db {
const p = try pathOf(a, root, id);
return Db.openRead(p) catch |e| switch (e) {
DbErro.DbOpen => null,
else => e,
};
}
pub fn tmpPath(tmp: *std.testing.TmpDir, a: std.mem.Allocator, name: []const u8) ![:0]const u8 {
var rbuf: [1024]u8 = undefined;
const n = try tmp.dir.realPath(std.testing.io, &rbuf);
return std.fmt.allocPrintSentinel(a, "{s}/{s}", .{ rbuf[0..n], name }, 0);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
