// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ISO weeks: known dates, year edges (week 1 in December, week 53), local time shift, text round trip, bad text
// Flo: dates > weekOf / weekPars > year, week, Monday
// I/O: pure, no files
// Run: zig build test -Dfile=ru-week-calc-test.zig
// ===================================================================
const std = @import("std"); const wk = @import("ru-week-calc.zig"); const tt = std.testing; const eq = tt.expectEqual;
fn at(year: i64, mont: i64, dayz: i64, hour: i64) i64 { return (wk.daysOf(year, mont, dayz) * 86_400 + hour * 3600) * 1000; }
fn chek(mill: i64, utcz: i32, year: u16, week: u8) !void { const ww = wk.weekOf(mill, utcz); try eq(year, ww.year); try eq(week, ww.week); }
test "daysOf matches the epoch" { try eq(@as(i64, 0), wk.daysOf(1970, 1, 1)); try eq(@as(i64, 20_796), wk.daysOf(2026, 12, 9)); try eq(@as(i64, 10_957), wk.daysOf(2000, 1, 1)); }
test "known ISO weeks, year edges" { try chek(at(2026, 12, 9, 12), 0, 2026, 50); try chek(at(2026, 1, 1, 12), 0, 2026, 1); try chek(at(2024, 12, 30, 12), 0, 2025, 1); try chek(at(2021, 1, 3, 12), 0, 2020, 53); try chek(at(2027, 1, 1, 12), 0, 2026, 53); try chek(at(2026, 12, 28, 12), 0, 2026, 53); }
test "local time moves the day edge: Sunday 20:00 UTC is Monday in UTC+7" { try chek(at(2026, 12, 13, 20), 0, 2026, 50); try chek(at(2026, 12, 13, 20), 420, 2026, 51); const ww = wk.weekOf(at(2026, 12, 9, 12), 420); try eq(at(2026, 12, 7, 0) - 420 * 60_000, ww.from); try eq(ww.from + 7 * 86_400_000, ww.toto); }
test "text round trip; bad text and a missing week 53 = null; weekLast is the week before" { var buff: [8]u8 = undefined; const ww = wk.weekPars("2026-W50", 420).?; try tt.expectEqualStrings("2026-W50", wk.weekText(&buff, ww)); try eq(wk.weekOf(at(2026, 12, 9, 12), 420).from, ww.from); try tt.expect(wk.weekPars("2026-W53", 0) != null); try tt.expect(wk.weekPars("2025-W53", 0) == null);
for ([_][]const u8{ "2026-50", "2026W50x", "2026-W00", "2026-W54", "abcd-W01", "1970-W01" }) |one| try tt.expect(wk.weekPars(one, 0) == null); const last = wk.weekLast(at(2026, 12, 9, 12), 0); try eq(@as(u8, 49), last.week); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
