// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Data sync disk side: which files count, safe SQLite snapshots, safe writes
// Flo: walk the listed folders > keep listed endings, skip cache/profile/queue > SQLite = VACUUM INTO copy, stable hash > write only when no app holds the DB > old copy to the repo trash
// I/O: data root + lists + temp folder > Scan {items, data, marks, hold}; writes only under the data root and the trash; nothing removed but our own temp copy
// ===================================================================
const std = @import("std");
const plan = @import("ru-vaul-plan.zig");
const disk = @import("ru-vaul-disk.zig");
const tarz = @import("ut-tarz-pack.zig");
const sqlc = struct { pub const Db = opaque {}; pub extern fn sqlite3_open_v2(path: [*:0]const u8, out: *?*Db, flags: c_int, vfs: ?[*:0]const u8) c_int; pub extern fn sqlite3_close(db: ?*Db) c_int; pub extern fn sqlite3_busy_timeout(db: ?*Db, msec: c_int) c_int; pub extern fn sqlite3_exec(db: ?*Db, sql: [*:0]const u8, call: ?*const anyopaque, arg: ?*anyopaque, errz: ?*?[*:0]u8) c_int; };
pub const CF = .{ .magi = "SQLite format 3\x00", .rdon = 1, .rdwr = 2, .busy = 5000, .head = 100, .tras = "_part", .snap = "part-snap.db", .side = [_][]const u8{ "-wal", "-shm", "-journal" }, .tryz = 99 };
pub const Rule = struct { incl: []const []const u8, extn: []const []const u8, excl: []const []const u8, maxz: u64 };
pub const Mark = struct { size: u64, mtim: i96, wals: u64 };
pub const Scan = struct { items: []plan.Item, data: std.StringHashMap([]const u8), mark: std.StringHashMap(Mark), hold: [][]const u8 };
pub fn isSqli(data: []const u8) bool { return data.len >= CF.head and std.mem.startsWith(u8, data, CF.magi); }
pub fn shaOf(allo: std.mem.Allocator, data: []const u8) ![]u8 {
if (!isSqli(data)) return disk.shaHex(allo, data);
// journal mode, change counter, schema cookie and writer version differ between equal copies
var head: [CF.head]u8 = data[0..CF.head].*;
for ([_][2]usize{ .{ 18, 20 }, .{ 24, 28 }, .{ 40, 44 }, .{ 92, 100 } }) |span| @memset(head[span[0]..span[1]], 0);
var hash = std.crypto.hash.sha2.Sha256.init(.{});
hash.update(&head);
hash.update(data[CF.head..]);
const hexz = std.fmt.bytesToHex(hash.finalResult(), .lower);
return allo.dupe(u8, &hexz);
}
pub fn wanted(rule: Rule, path: []const u8) bool {
if (!tarz.pathSafe(path) or disk.listMatch(path, rule.excl)) return false;
for (rule.incl) |pref| {
if (pref.len == 0 or pref[pref.len - 1] != '/' or !std.mem.startsWith(u8, path, pref)) continue;
for (rule.extn) |extn| { if (std.ascii.endsWithIgnoreCase(path, extn)) return true; }
return false;
}
return false;
}
fn dbOpen(allo: std.mem.Allocator, path: []const u8, flag: c_int, busy: c_int) !?*sqlc.Db {
var hand: ?*sqlc.Db = null;
if (sqlc.sqlite3_open_v2(try allo.dupeSentinel(u8, path, 0), &hand, flag, null) != 0) { _ = sqlc.sqlite3_close(hand); return error.SqliOpen; }
_ = sqlc.sqlite3_busy_timeout(hand, busy);
return hand;
}
fn dbExec(allo: std.mem.Allocator, hand: ?*sqlc.Db, sql: []const u8) !void { if (sqlc.sqlite3_exec(hand, try allo.dupeSentinel(u8, sql, 0), null, null, null) != 0) return error.SqliExec; }
pub fn snapRead(allo: std.mem.Allocator, iozz: std.Io, from: []const u8, tmpd: []const u8, maxz: u64) ![]u8 {
try std.Io.Dir.cwd().createDirPath(iozz, tmpd);
const snap = try std.fs.path.join(allo, &.{ tmpd, CF.snap });
std.Io.Dir.cwd().deleteFile(iozz, snap) catch |err| switch (err) { error.FileNotFound => {}, else => return err };
const hand = try dbOpen(allo, from, CF.rdon, CF.busy);
defer _ = sqlc.sqlite3_close(hand);
try dbExec(allo, hand, try std.mem.concat(allo, u8, &.{ "VACUUM INTO '", try std.mem.replaceOwned(u8, allo, snap, "'", "''"), "';" }));
const data = try std.Io.Dir.cwd().readFileAlloc(iozz, snap, allo, .limited(maxz * 2));
try std.Io.Dir.cwd().deleteFile(iozz, snap);
return data;
}
pub fn markOf(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !?Mark {
const info = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch |err| switch (err) { error.FileNotFound => return null, else => return err };
var mark: Mark = .{ .size = info.size, .mtim = info.mtime.nanoseconds, .wals = 0 };
const walz = std.Io.Dir.cwd().statFile(iozz, try std.mem.concat(allo, u8, &.{ path, CF.side[0] }), .{}) catch return mark;
mark.wals = walz.size;
if (walz.size > 0) mark.mtim = @max(mark.mtim, walz.mtime.nanoseconds);
return mark;
}
fn scanOne(allo: std.mem.Allocator, iozz: std.Io, full: []const u8, tmpd: []const u8, maxz: u64, mark: Mark) ![]const u8 {
if (mark.size + mark.wals > maxz) return error.TooBig;
const data = try std.Io.Dir.cwd().readFileAlloc(iozz, full, allo, .limited(maxz + 1));
return if (isSqli(data)) snapRead(allo, iozz, full, tmpd, maxz) else data;
}
pub fn scan(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, rule: Rule, tmpd: []const u8) !Scan {
var items: std.ArrayList(plan.Item) = .empty;
var hold: std.ArrayList([]const u8) = .empty;
var data = std.StringHashMap([]const u8).init(allo);
var marks = std.StringHashMap(Mark).init(allo);
for (rule.incl) |pref| {
if (pref.len < 2 or pref[pref.len - 1] != '/') continue;
var dirz = std.Io.Dir.cwd().openDir(iozz, try std.fs.path.join(allo, &.{ root, pref }), .{ .iterate = true }) catch |err| switch (err) { error.FileNotFound => continue, else => return err };
defer dirz.close(iozz);
var walk = try dirz.walk(allo);
defer walk.deinit();
while (try walk.next(iozz)) |entr| {
const path = try std.mem.concat(allo, u8, &.{ pref, entr.path });
std.mem.replaceScalar(u8, path, '\\', '/');
if (entr.kind == .directory) { if (disk.listMatch(try std.mem.concat(allo, u8, &.{ path, "/_" }), rule.excl)) walk.leave(iozz); continue; }
if (entr.kind != .file or !wanted(rule, path) or data.contains(path)) continue;
const full = try std.fs.path.join(allo, &.{ root, path });
const mark = (markOf(allo, iozz, full) catch null) orelse { try hold.append(allo, path); continue; };
const body = scanOne(allo, iozz, full, tmpd, rule.maxz, mark) catch { try hold.append(allo, path); continue; };
try items.append(allo, .{ .path = path, .shaz = try shaOf(allo, body), .mtim = @intCast(@divFloor(mark.mtim, std.time.ns_per_s)), .size = body.len });
try data.put(path, body);
try marks.put(path, mark);
}
}
return .{ .items = try items.toOwnedSlice(allo), .data = data, .mark = marks, .hold = try hold.toOwnedSlice(allo) };
}
fn idle(allo: std.mem.Allocator, path: []const u8) bool {
const hand = dbOpen(allo, path, CF.rdwr, 0) catch return false;
defer _ = sqlc.sqlite3_close(hand);
dbExec(allo, hand, "PRAGMA locking_mode=EXCLUSIVE;BEGIN EXCLUSIVE;COMMIT;") catch return false;
return true;
}
fn asideName(allo: std.mem.Allocator, trsh: []const u8, rel: []const u8, stmp: []const u8, tryn: usize) ![]u8 {
const base = try std.fs.path.join(allo, &.{ trsh, CF.tras, rel });
return if (tryn == 0) base else std.fmt.allocPrint(allo, "{s}{s}-{d}", .{ base, stmp, tryn });
}
pub fn asideWrit(allo: std.mem.Allocator, iozz: std.Io, trsh: []const u8, rel: []const u8, data: []const u8, stmp: []const u8) !void {
var tryn: usize = 0;
while (tryn < CF.tryz) : (tryn += 1) {
const dest = try asideName(allo, trsh, rel, stmp, tryn);
if (std.fs.path.dirname(dest)) |parn| try std.Io.Dir.cwd().createDirPath(iozz, parn);
std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = dest, .data = data, .flags = .{ .exclusive = true } }) catch |err| switch (err) { error.PathAlreadyExists => continue, else => return err };
return;
}
return error.PathAlreadyExists;
}
fn asideMove(allo: std.mem.Allocator, iozz: std.Io, from: []const u8, trsh: []const u8, rel: []const u8, stmp: []const u8) !void {
var tryn: usize = 0;
while (tryn < CF.tryz) : (tryn += 1) {
const dest = try asideName(allo, trsh, rel, stmp, tryn);
if (std.fs.path.dirname(dest)) |parn| try std.Io.Dir.cwd().createDirPath(iozz, parn);
std.Io.Dir.cwd().renamePreserve(from, std.Io.Dir.cwd(), dest, iozz) catch |err| switch (err) { error.PathAlreadyExists => continue, error.FileNotFound => return, else => return err };
return;
}
return error.PathAlreadyExists;
}
pub const Done = enum { done, race, busy };
// data = null only moves the local copy aside (a delete from the far side)
pub fn applyOne(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, trsh: []const u8, rel: []const u8, want: ?Mark, data: ?[]const u8, save: bool, stmp: []const u8) !Done {
const full = try std.fs.path.join(allo, &.{ root, rel });
const have = try markOf(allo, iozz, full);
if ((have == null) != (want == null)) return .race;
if (have) |mark| {
if (mark.size != want.?.size or mark.mtim != want.?.mtim or mark.wals != want.?.wals) return .race;
var headb: [CF.magi.len]u8 = undefined;
var file = try std.Io.Dir.cwd().openFile(iozz, full, .{});
const got = try file.readPositionalAll(iozz, &headb, 0);
file.close(iozz);
const sqlz = got == headb.len and std.mem.eql(u8, &headb, CF.magi);
if (sqlz and !idle(allo, full)) return .busy;
}
// side files first: a stale log beside a new database would corrupt it
for (CF.side) |side| {
const name = try std.mem.concat(allo, u8, &.{ full, side });
_ = std.Io.Dir.cwd().statFile(iozz, name, .{}) catch continue;
asideMove(allo, iozz, name, trsh, try std.mem.concat(allo, u8, &.{ rel, side }), stmp) catch return .busy;
}
if (have != null and (save or data == null)) asideMove(allo, iozz, full, trsh, rel, stmp) catch return .busy;
if (data) |body| disk.atomWrit(allo, iozz, full, body) catch return .busy;
return .done;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
