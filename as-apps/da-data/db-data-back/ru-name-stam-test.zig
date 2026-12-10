// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for clash names and the local time stamp
// Flo: inputs > helper > expected text
// I/O: pure, no files
// Run: zig build test -Dfile=ru-name-stam-test.zig
// ===================================================================
const std = @import("std"); const rm = @import("ru-name-stam.zig"); const tt = std.testing; const es = tt.expectEqualStrings;
test "clash names keep the extension; folders have none" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator();
try es("b/261101_S", try rm.clashName(aa, "b/261101", "S", 1)); try es("d/x_261209_093000.jpg", try rm.clashName(aa, "d/x.jpg", "261209_093000", 1)); try es("d/x_S-2.jpg", try rm.clashName(aa, "d/x.jpg", "S", 2)); try es("d/noext_S", try rm.clashName(aa, "d/noext", "S", 0)); try es("d/.env_S-3", try rm.clashName(aa, "d/.env", "S", 3)); try es("a.b_S.c", try rm.clashName(aa, "a.b.c", "S", 1)); }
test "stampOf: yyMMdd_HHmmss in local time" { var buff: [13]u8 = undefined; try es("700101_000000", rm.stampOf(&buff, 0, 0)); try es("261130_005320", rm.stampOf(&buff, 1_796_000_000_000, 0)); try es("261130_075320", rm.stampOf(&buff, 1_796_000_000_000, 420)); try es("700101_000000", rm.stampOf(&buff, 0, -300)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
