// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for local calendar days: parse (good, bad, leap), print round trip, window edges at UTC+7, day and hour of a time
// Flo: fixed inputs > dayParse / dayText / window / dayOf / hourOf > expected values
// I/O: none (pure)
// Run: zig build test -Dfile=ru-dige-days-test.zig
// ===================================================================
const std = @import("std"); const dz = @import("ru-dige-days.zig"); const tt = std.testing; const eq = tt.expectEqual;
test "dayParse: epoch, known days, leap rules, bad shapes" { try eq(@as(?i64, 0), dz.dayParse("1970-01-01")); try eq(@as(?i64, 20_795), dz.dayParse("2026-12-08")); try tt.expect(dz.dayParse("2024-02-29") != null); try tt.expect(dz.dayParse("2000-02-29") != null);
for ([_][]const u8{ "2026-02-29", "1900-02-29", "2026-13-01", "2026-00-10", "2026-04-31", "2026-12-32", "1969-12-31", "2026-1-08", "2026/12/08", "2026-12-0a", "", "+026-12-08", "20261208" }) |bad| try eq(@as(?i64, null), dz.dayParse(bad)); }
test "dayText round trip over 30 years, every day" { var buff: [10]u8 = undefined; var day: i64 = dz.dayParse("2000-01-01").?; const endz = dz.dayParse("2030-12-31").?; while (day <= endz) : (day += 1) { const text = dz.dayText(&buff, day); try eq(@as(?i64, day), dz.dayParse(text)); } try tt.expectEqualStrings("2026-12-08", dz.dayText(&buff, 20_795)); try tt.expectEqualStrings("1970-01-01", dz.dayText(&buff, 0)); }
test "window at UTC+7: local midnight = 17:00 UTC the day before; dayOf and hourOf agree at the edges" { const day = dz.dayParse("2026-12-08").?; const wind = dz.window(day, 420); try eq(day * 86_400_000 - 7 * 3_600_000, wind.from); try eq(wind.from + 86_400_000, wind.toto); try eq(day, dz.dayOf(wind.from, 420)); try eq(day - 1, dz.dayOf(wind.from - 1, 420)); try eq(day + 1, dz.dayOf(wind.toto, 420)); try eq(@as(u8, 0), dz.hourOf(wind.from, 420)); try eq(@as(u8, 23), dz.hourOf(wind.toto - 1, 420));
const west = dz.window(day, -300); try eq(day * 86_400_000 + 5 * 3_600_000, west.from); try eq(@as(u8, 0), dz.hourOf(west.from, -300)); try eq(@as(u8, 19), dz.hourOf(0, -300)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
