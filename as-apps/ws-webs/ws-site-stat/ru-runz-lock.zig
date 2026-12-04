// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One writing run at a time per account root
// Flo: take: create <root>/.cache/run.lock exclusive ? hold : (holder pid gone or older than budget+grace) ? move aside, create : busy > release at command end
// I/O: io, arena, account root, run budget seconds, now ms > bool (this process holds the lock)
// ===================================================================
pub const std = @import("std");
pub const pk = @import("pc-proc-kill.zig");
pub const fa = @import("fs-file-atom.zig");
pub const CF = .{ .grace_s = @as(i64, 300), .alive_max_s = @as(i64, 86400), .name = "run.lock", .dir = ".cache" };
pub var held_buf: [2048]u8 = undefined;
pub var held_len: usize = 0;
pub fn lockPath(a: std.mem.Allocator, root: []const u8) ![]u8 {
return std.fs.path.join(a, &.{ root, CF.dir, CF.name });
}
pub fn create(io: std.Io, p: []const u8, now: i64) bool {
var f = std.Io.Dir.cwd().createFile(io, p, .{ .exclusive = true }) catch return false;
var b: [48]u8 = undefined;
f.writeStreamingAll(io, std.fmt.bufPrint(&b, "{d} {d}\n", .{ pk.selfPid(), now }) catch "") catch {};
f.close(io);
return true;
}
pub const Holder = enum { gone, alive, unknown };
pub fn holder(io: std.Io, a: std.mem.Allocator, p: []const u8) Holder {
const text = fa.read(io, a, p, 256) catch return .unknown;
var it = std.mem.tokenizeAny(u8, text, " \r\n");
const pid = std.fmt.parseInt(u32, it.next() orelse return .unknown, 10) catch return .unknown;
return if (pid != pk.selfPid() and !pk.alive(pid)) .gone else .alive;
}
pub fn take(io: std.Io, a: std.mem.Allocator, root: []const u8, budget_s: u32, now: i64) bool {
if (held_len > 0) return true;
const p = lockPath(a, root) catch return false;
if (p.len > held_buf.len) return false;
fa.mkdirs(io, std.fs.path.dirname(p).?) catch return false;
if (!create(io, p, now)) {
const st = std.Io.Dir.cwd().statFile(io, p, .{}) catch return false;
const age_s = @divFloor(now - @as(i64, @intCast(st.mtime.toMilliseconds())), 1000);
const old_after: i64 = switch (holder(io, a, p)) {
.gone => std.math.minInt(i64),
.alive => CF.alive_max_s,
.unknown => @as(i64, budget_s) + CF.grace_s,
};
if (age_s <= old_after) return false;
const aside = std.fmt.allocPrint(a, "{s}.stale-{d}", .{ p, now }) catch return false;
std.Io.Dir.rename(std.Io.Dir.cwd(), p, std.Io.Dir.cwd(), aside, io) catch return false;
std.Io.Dir.cwd().deleteFile(io, aside) catch {};
if (!create(io, p, now)) return false;
}
@memcpy(held_buf[0..p.len], p);
held_len = p.len;
return true;
}
pub fn release(io: std.Io) void {
if (held_len == 0) return;
std.Io.Dir.cwd().deleteFile(io, held_buf[0..held_len]) catch {};
held_len = 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
