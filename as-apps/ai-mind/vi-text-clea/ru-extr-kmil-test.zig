// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the odometer reader: vạn forms, plain km, miles, odo bare, clashes, ranges
// Flo: folded ad text > kmRun > compare value, mile flag, warn bits
// I/O: none (pure)
// Run: zig build test -Dfile=ru-extr-kmil-test.zig
// ===================================================================
const std = @import("std"); const kmil = @import("ru-extr-kmil.zig"); const nb = @import("ru-extr-numb.zig");
const eq = std.testing.expectEqual;
fn chk(txt: []const u8, val: ?u64, mile: bool, warn: u16) !void { const got = kmil.kmRun(txt); try eq(val, got.val); try eq(mile, got.mile); try eq(warn, got.warn); }
test "van forms: 7 van, 5van, 5,9 van, 3,4 van, 1van6, 2 van with no unit" { try chk("odo: 7 van km", 70000, false, 0); try chk("odo: 5van km", 50000, false, 0); try chk("xe 1 chu, 5,9 van km, full", 59000, false, 0); try chk("di co 3,4 van km zin", 34000, false, 0); try chk("chay 1van6 km", 16000, false, 0); try chk("chay 2 van ..xe dep", 20000, false, 0); try chk("chay hon 1 van km", 10000, false, 0); try chk("chay hon 6vankm", 60000, false, 0); }
test "v forms need a unit: 7v km, 2v1 km, 8v5 km, 1.8v km, 5v miles; 1.8v 2022 is a trim, not km" { try chk("lan banh 7v km", 70000, false, 0); try chk("lan banh 2v1 km full bd", 21000, false, 0); try chk("2v15 km", 21500, false, 0); try chk("2v123 km", 21230, false, 0); try chk("lan banh 8v5 km", 85000, false, 0); try chk("chay zin 1.8v km", 18000, false, 0); try chk("3v6 km zin", 36000, false, 0); try chk("toyota corolla cross 1.8v 2022", null, false, 0); try chk("xe 2.0v 5000", null, false, 0); }
test "miles keep their unit: 5v miles, 45000 miles; km stays km" { try chk("odo 5v miles full lich su", 50000, true, 0); try chk("odo 45000 miles", 45000, true, 0); try chk("odo 45000 mile", 45000, true, 0); try chk("odo 45000 km", 45000, false, 0); }
test "plain km: 12.000 km, 55.000km, 50000km, 4000km, 110.000 km, 19 ngan km, 0 km" { try chk("odo: 12.000 km", 12000, false, 0); try chk("odo: 55.000km, 1 chu", 55000, false, 0); try chk("chay 50000km", 50000, false, 0); try chk("4000km con mui xe moi", 4000, false, 0); try chk("chay chuan 60.000 km zin", 60000, false, 0); try chk("lan banh co 19 ngan km", 19000, false, 0); try chk("xe moi 0 km", 0, false, 0); try chk("chay 1.234.567 km", 1234567, false, 0); }
test "plain km refuses decimals and speeds: 12,5 km, 120 km/h" { try chk("chay 12,5 km", null, false, 0); try chk("toc do 120 km/h", null, false, 0); try chk("chay 80 km/h roi 60.000 km", 60000, false, 0); try chk("chay 5 kmh", null, false, 0); }
test "odo with a bare number counts when it is 1000 or more and has no unit" { try chk("odo 45000 full", 45000, false, 0); try chk("odo: 45.000", 45000, false, 0); try chk("odo 500", null, false, 0); try chk("odo 1,5 xe", null, false, 0); try chk("model odo2 45000", null, false, 0); try chk("kodo 45000", null, false, 0); }
test "the same value twice is fine; odo words break a tie; no tie-breaker is a clash" { try chk("7v km, odo 70.000 km", 70000, false, 0); try chk("bao hanh 100.000 km, odo 45.000 km", 45000, false, 0); try chk("5 van km hoac 100.000 km", null, false, nb.warnBit("km_multi")); try chk("odo 5 van km, chay 7 van km", null, false, nb.warnBit("km_multi")); try chk("45.000 km va 45.000 miles", null, false, nb.warnBit("km_multi")); }
test "range and junk: over 2 million is refused; empty text; a word starting with v is not vạn" { try chk("odo 3.000.000 km", null, false, nb.warnBit("km_range")); try chk("odo 2.000.000 km", 2000000, false, 0); try chk("", null, false, 0); try chk("2 van km 3 van", null, false, nb.warnBit("km_multi")); try chk("vios 2 vios km", null, false, 0); }
test "more than 8 numbers: extra ones are ignored, the first 8 still decide" { try chk("5 van km 5 van km 5 van km 5 van km 5 van km 5 van km 5 van km 5 van km 9 van km", 50000, false, 0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
