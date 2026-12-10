// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for dHash: same picture = same hash, small noise and a new size stay near, other pictures are far, flat pictures flagged
// Flo: te-jpeg-make grid > decode > dhasOf > hamm
// I/O: in-memory only
// Run: zig build test -Dfile=im-dhas-make-test.zig
// ===================================================================
const std = @import("std"); const dh = @import("im-dhas-make.zig"); const jd = @import("im-jpeg-deco.zig"); const jm = @import("te-jpeg-make.zig");
const tt = std.testing;
fn hashOf(aa: std.mem.Allocator, wide: u16, high: u16, grid: []const i32) !u64 { return dh.dhasOf(try jd.decode(aa, try jm.make(aa, .{ .wide = wide, .high = high, .ydcz = grid, .colr = true }))); }
test "same picture same hash; noise and a resize stay within 6 bits; other pictures far" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const one = try jm.grid(aa, 144, 128, 5); const base = try hashOf(aa, 144, 128, one); try tt.expectEqual(base, try hashOf(aa, 144, 128, one));
const nois = try aa.dupe(i32, one); var rand = std.Random.DefaultPrng.init(9); for (nois) |*px| px.* += rand.random().intRangeAtMost(i32, -6, 6); try tt.expect(dh.hamm(base, try hashOf(aa, 144, 128, nois)) <= 6); const bigr = try jm.grid(aa, 288, 256, 5); try tt.expect(dh.hamm(base, try hashOf(aa, 288, 256, bigr)) <= 6);
var minz: u32 = 64; var seed: u64 = 100; while (seed < 130) : (seed += 1) minz = @min(minz, dh.hamm(base, try hashOf(aa, 144, 128, try jm.grid(aa, 144, 128, seed)))); try tt.expect(minz > 12); try tt.expect(!dh.flat(base)); }
test "flat picture is flagged; tiny picture still hashes; empty is refused" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const flat: [16]i32 = @splat(300); try tt.expect(dh.flat(try hashOf(aa, 32, 32, &flat))); _ = try dh.dhasOf(.{ .wide = 1, .high = 1, .pixz = @constCast(&[_]i32{5}) }); try tt.expectError(error.BadData, dh.dhasOf(.{ .wide = 0, .high = 0, .pixz = &.{} })); try tt.expectEqual(@as(u32, 64), dh.hamm(0, std.math.maxInt(u64))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
