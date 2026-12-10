// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-imgz-size: fit never upscales, keeps the ratio; resize keeps flat colors and averages boxes
// Flo: fit cases > flat image > 2x2 to 1x1 average > bad sizes refused
// I/O: in-memory buffers only
// Run: zig build test -Dfile=ru-imgz-size-test.zig
// ===================================================================
const std = @import("std"); const sz = @import("ru-imgz-size.zig"); const tt = std.testing;
test "fit: small stays, big shrinks by ratio, never zero" { const a = sz.fit(800, 600, 2048); try tt.expectEqual(@as(u32, 800), a.wide); try tt.expectEqual(@as(u32, 600), a.high); const b = sz.fit(4000, 3000, 2000); try tt.expectEqual(@as(u32, 2000), b.wide); try tt.expectEqual(@as(u32, 1500), b.high); const c = sz.fit(960, 1280, 640); try tt.expectEqual(@as(u32, 480), c.wide); try tt.expectEqual(@as(u32, 640), c.high); const d = sz.fit(10000, 3, 320); try tt.expectEqual(@as(u32, 320), d.wide); try tt.expectEqual(@as(u32, 1), d.high); }
test "resize: a flat image stays flat at any size" { const srcz = try tt.allocator.alloc(u8, 7 * 5 * 3); defer tt.allocator.free(srcz); for (0..35) |ix| { srcz[ix * 3] = 10; srcz[ix * 3 + 1] = 200; srcz[ix * 3 + 2] = 77; } const outp = try sz.resize(tt.allocator, srcz, 7, 5, 3, 2); defer tt.allocator.free(outp); try tt.expectEqual(@as(usize, 18), outp.len); for (0..6) |ix| { try tt.expectEqual(@as(u8, 10), outp[ix * 3]); try tt.expectEqual(@as(u8, 200), outp[ix * 3 + 1]); try tt.expectEqual(@as(u8, 77), outp[ix * 3 + 2]); } }
test "resize: 2x2 to 1x1 is the average; same size is a copy" { const srcz = [_]u8{ 0, 0, 0, 100, 100, 100, 200, 200, 200, 100, 100, 100 }; const outp = try sz.resize(tt.allocator, &srcz, 2, 2, 1, 1); defer tt.allocator.free(outp); try tt.expectEqual(@as(u8, 100), outp[0]); const same = try sz.resize(tt.allocator, &srcz, 2, 2, 2, 2); defer tt.allocator.free(same); try tt.expectEqualSlices(u8, &srcz, same); }
test "resize: bad sizes are refused" { const srcz = [_]u8{ 1, 2, 3 }; try tt.expectError(error.BadSize, sz.resize(tt.allocator, &srcz, 2, 2, 1, 1)); try tt.expectError(error.BadSize, sz.resize(tt.allocator, &srcz, 1, 1, 0, 1)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
