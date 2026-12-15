// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the ready flag
// Flo: all there > each part missing > cars need brand, model, year > other niches do not > photo limit edge
// I/O: values and niche settings > Redy; no disk
// Run: zig build test -Dfile=ru-rank-redy-test.zig
// ===================================================================
const std = @import("std"); const re = @import("ru-rank-redy.zig"); const cfgz = @import("cf-conf-load.zig"); const pr = @import("st-pmzz-read.zig");
const tt = std.testing; const eq = tt.expectEqual; const es = tt.expectEqualStrings;
const CARS: cfgz.Nich = .{ .redy_spec = true };
const GOOD: pr.Prod = .{ .found = true, .pric = 500, .medi = 3, .text = "Ford Everest 2020", .bran = "Ford", .modl = "Everest", .year = 2020 };
test "a full car is ready, nothing missing" { var arn = std.heap.ArenaAllocator.init(tt.allocator); defer arn.deinit(); const got = try re.redyOf(arn.allocator(), GOOD, CARS); try eq(true, got.redy); try es("", got.miss); }
test "each missing part is named, in a fixed order" { var arn = std.heap.ArenaAllocator.init(tt.allocator); defer arn.deinit(); const aa = arn.allocator(); var one = GOOD; one.pric = 0; var got = try re.redyOf(aa, one, CARS); try eq(false, got.redy); try es("price", got.miss); one = GOOD; one.text = "  \n"; got = try re.redyOf(aa, one, CARS); try es("text", got.miss); one = GOOD; one.bran = ""; got = try re.redyOf(aa, one, CARS); try es("brand", got.miss); one = GOOD; one.modl = ""; got = try re.redyOf(aa, one, CARS); try es("model", got.miss); one = GOOD; one.year = 0; got = try re.redyOf(aa, one, CARS); try es("year", got.miss); got = try re.redyOf(aa, .{}, CARS); try es("price, text, photos 0, brand, model, year", got.miss); }
test "photo limit: exactly the minimum passes, one less does not; the limit is a setting" { var arn = std.heap.ArenaAllocator.init(tt.allocator); defer arn.deinit(); const aa = arn.allocator(); var one = GOOD; one.medi = 2; var got = try re.redyOf(aa, one, CARS); try eq(false, got.redy); try es("photos 2", got.miss); one.medi = 3; got = try re.redyOf(aa, one, CARS); try eq(true, got.redy); var low = CARS; low.redy_phot_minz = 0; got = try re.redyOf(aa, .{ .pric = 1, .text = "x", .bran = "a", .modl = "b", .year = 1 }, low); try eq(true, got.redy); }
test "a niche without redy_spec does not need brand, model or year" { var arn = std.heap.ArenaAllocator.init(tt.allocator); defer arn.deinit(); const got = try re.redyOf(arn.allocator(), .{ .pric = 10, .medi = 4, .text = "sofa" }, .{}); try eq(true, got.redy); try es("", got.miss); }
test "redy_disk counts the files on disk, not the photos pm lists; unchecked (-1) falls back to pm" { var arn = std.heap.ArenaAllocator.init(tt.allocator); defer arn.deinit(); const aa = arn.allocator(); var dsk = CARS; dsk.redy_disk = true; var one = GOOD; one.medi = 9; one.disk = 2; var got = try re.redyOf(aa, one, dsk); try eq(false, got.redy); try es("local photos 2", got.miss); got = try re.redyOf(aa, one, CARS); try eq(true, got.redy); one.disk = 3; got = try re.redyOf(aa, one, dsk); try eq(true, got.redy); one.disk = -1; one.medi = 1; got = try re.redyOf(aa, one, dsk); try es("photos 1", got.miss); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
