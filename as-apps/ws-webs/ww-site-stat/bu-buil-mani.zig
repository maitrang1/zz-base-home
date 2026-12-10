// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Remember what the last build wrote, per file
// Flo: load(dir): read-only open, no state yet = empty > rows ; save(dir): one transaction: drop that folder's rows, insert the new ones ; log(): one build_log row
// I/O: arena, account root, site id, folder kind (deploy | deploy-stage | export), rows > Manifest{ rows } / rows in .cache/<site>/state.db
// ===================================================================
pub const std = @import("std");
pub const ds = @import("db-site-stor.zig");
pub const Row = struct { rel: []const u8, sha: []const u8, size: u64, step: []const u8, host: bool = false };
pub const Manifest = struct { rows: []const Row = &.{} };
pub fn load(a: std.mem.Allocator, root: []const u8, id: []const u8, dir: []const u8) !Manifest {
const db = (try ds.peekSite(a, root, id)) orelse return .{};
defer db.close();
const st = try db.prep("SELECT rel, sha, size, step, host FROM build_file WHERE dir=?1 ORDER BY host, rel");
defer st.done();
st.text(1, dir);
var rows: std.ArrayListUnmanaged(Row) = .empty;
while (try st.step()) try rows.append(a, .{ .rel = try st.colDup(a, 0), .sha = try st.colDup(a, 1), .size = @intCast(@max(st.colInt(2), 0)), .step = try st.colDup(a, 3), .host = st.colInt(4) != 0 });
return .{ .rows = rows.items };
}
pub fn save(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8, dir: []const u8, rows: []const Row) !void {
const db = try ds.openSite(io, a, root, id);
defer db.close();
try db.exec("BEGIN IMMEDIATE");
errdefer db.exec("ROLLBACK") catch {};
const del = try db.prep("DELETE FROM build_file WHERE dir=?1");
del.text(1, dir);
_ = del.step() catch |e| {
del.done();
return e;
};
del.done();
const ins = try db.prep("INSERT INTO build_file(dir, host, rel, sha, size, step) VALUES(?1, ?2, ?3, ?4, ?5, ?6)");
defer ins.done();
for (rows) |r| {
ins.reset();
ins.text(1, dir);
ins.int(2, @intFromBool(r.host));
ins.text(3, r.rel);
ins.text(4, r.sha);
ins.int(5, @intCast(r.size));
ins.text(6, r.step);
_ = try ins.step();
}
try db.exec("COMMIT");
}
pub const Log = struct { ts: i64, run_id: []const u8, dir: []const u8, files: usize, written: usize, trashed: usize, ok: bool, msg: []const u8 };
pub fn log(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8, l: Log) !void {
const db = try ds.openSite(io, a, root, id);
defer db.close();
const st = try db.prep("INSERT INTO build_log(ts, run_id, dir, files, written, trashed, ok, msg) VALUES(?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8)");
defer st.done();
st.int(1, l.ts);
st.text(2, l.run_id);
st.text(3, l.dir);
st.int(4, @intCast(l.files));
st.int(5, @intCast(l.written));
st.int(6, @intCast(l.trashed));
st.int(7, @intFromBool(l.ok));
st.text(8, l.msg);
_ = try st.step();
}
pub fn index(a: std.mem.Allocator, m: Manifest) !std.StringHashMapUnmanaged(Row) {
var map: std.StringHashMapUnmanaged(Row) = .empty;
for (m.rows) |r| try map.put(a, try std.mem.concat(a, u8, &.{ if (r.host) "@" else "", r.rel }), r);
return map;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
