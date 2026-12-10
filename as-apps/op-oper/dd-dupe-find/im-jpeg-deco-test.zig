// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the baseline JPEG DC reader: gray, 4:2:0 with odd size and restarts, AC skipping, FF stuffing, refusals
// Flo: te-jpeg-make bytes > decode > luma DC grid equals the input; bad input > typed error
// I/O: in-memory bytes only
// Run: zig build test -Dfile=im-jpeg-deco-test.zig
// ===================================================================
const std = @import("std"); const jd = @import("im-jpeg-deco.zig"); const jm = @import("te-jpeg-make.zig");
const tt = std.testing;
fn round(opts: jm.Opts) !void { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const byte = try jm.make(aa, opts); const gray = try jd.decode(aa, byte); try tt.expectEqual((@as(u32, opts.wide) + 7) / 8, gray.wide); try tt.expectEqual((@as(u32, opts.high) + 7) / 8, gray.high); try tt.expectEqualSlices(i32, opts.ydcz, gray.pixz); }
test "gray picture: every block's DC comes back, with and without AC codes" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const grid = try jm.grid(aa, 64, 48, 7); try round(.{ .wide = 64, .high = 48, .ydcz = grid }); try round(.{ .wide = 64, .high = 48, .ydcz = grid, .acon = true }); }
test "4:2:0 color, odd size, restart every 3 MCUs: luma DC grid cropped right" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const grid = try jm.grid(aa, 70, 50, 11); try round(.{ .wide = 70, .high = 50, .ydcz = grid, .colr = true, .rint = 3, .acon = true }); try round(.{ .wide = 70, .high = 50, .ydcz = grid, .colr = true }); }
test "a data byte 0xFF is stuffed and read back" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); var grid: [64]i32 = undefined; for (&grid, 0..) |*one, ix| one.* = if (ix % 2 == 0) 1020 else -1020; const byte = try jm.make(aa, .{ .wide = 64, .high = 64, .ydcz = &grid }); var stuf = false; for (byte[0 .. byte.len - 1], 0..) |one, ix| { if (one == 0xFF and byte[ix + 1] == 0) stuf = true; } try tt.expect(stuf); try round(.{ .wide = 64, .high = 64, .ydcz = &grid }); }
test "refusals: not a JPEG, progressive, cut header, missing table" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectError(error.NotJpeg, jd.decode(aa, "\xFF\x0Ajxl-bytes")); try tt.expectError(error.NotJpeg, jd.decode(aa, "")); const grid = try jm.grid(aa, 16, 16, 3); try tt.expectError(error.Progressive, jd.decode(aa, try jm.make(aa, .{ .wide = 16, .high = 16, .ydcz = grid, .prog = true })));
const good = try jm.make(aa, .{ .wide = 16, .high = 16, .ydcz = grid }); try tt.expectError(error.BadData, jd.decode(aa, good[0..30])); try tt.expectError(error.BadData, jd.decode(aa, "\xFF\xD8\xFF\xD9")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
