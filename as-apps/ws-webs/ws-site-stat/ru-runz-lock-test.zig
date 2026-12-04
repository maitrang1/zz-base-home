// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-runz-lock.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-runz-lock.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-runz-lock.zig");
const pk = zsrc.pk;
const fa = zsrc.fa;
const CF = zsrc.CF;
const lockPath = zsrc.lockPath;
const create = zsrc.create;
const Holder = zsrc.Holder;
const holder = zsrc.holder;
const take = zsrc.take;
const release = zsrc.release;
test "second taker is busy; release frees it; a dead holder's lock is taken over" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
zsrc.held_len = 0;
const now: i64 = std.Io.Clock.real.now(io).toMilliseconds();
try std.testing.expect(take(io, a, root, 600, now));
zsrc.held_len = 0;
try std.testing.expect(!take(io, a, root, 600, now));
const p = try lockPath(a, root);
@memcpy(zsrc.held_buf[0..p.len], p);
zsrc.held_len = p.len;
release(io);
try std.testing.expect(!fa.exists(io, p));
try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = p, .data = "4000000000 1\n" });
try std.testing.expect(take(io, a, root, 600, now));
zsrc.held_len = 0;
try std.testing.expect(!take(io, a, root, 600, now + 2000 * 1000));
try std.testing.expect(take(io, a, root, 600, now + 90000 * 1000));
release(io);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
