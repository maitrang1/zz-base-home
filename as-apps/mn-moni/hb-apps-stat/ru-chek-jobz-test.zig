// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the job verdict: last line, civil date to days, line parse (local to UTC, exit code, bad lines), no log, failed, stale, green
// Flo: lastLine / daysOf / lineRead / jobJudge cases
// I/O: none
// Run: zig build test -Dfile=ru-chek-jobz-test.zig
// ===================================================================
const std = @import("std"); const cj = @import("ru-chek-jobz.zig"); const tt = std.testing; const eq = tt.expectEqual;
test "last line, days, parse" { try tt.expectEqualStrings("b", cj.lastLine("a\nb\r\n\n  \n")); try tt.expectEqualStrings("only", cj.lastLine("only")); try tt.expectEqualStrings("", cj.lastLine("\n\n")); try eq(@as(i64, 0), cj.daysOf(1970, 1, 1)); try eq(@as(i64, 20_431), cj.daysOf(2025, 12, 9)); try eq(@as(i64, 11_016), cj.daysOf(2000, 2, 29));
const one = cj.lineRead("2026-12-09 08:27:32  exit:0  801ms  $ x.bat queu-cars", 420).?; try eq(@as(i64, 0), one.code); try eq((cj.daysOf(2026, 12, 9) * 86_400 + 8 * 3600 + 27 * 60 + 32 - 420 * 60) * 1000, one.mill); try eq(@as(i64, -1), cj.lineRead("2026-12-09 08:27:32  exit:-1  5ms  $ x", 0).?.code);
for ([_][]const u8{ "", "chain: 7 ran", "2026-13-09 08:27:32  exit:0", "2026-12-09 08:27:32  no exit here", "2026/12/09 08:27:32  exit:0" }) |bad| try tt.expect(cj.lineRead(bad, 0) == null); }
test "job verdicts" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const nowz = (cj.daysOf(2026, 12, 9) * 86_400 + 9 * 3600) * 1000; try tt.expectEqualStrings("redz", (try cj.jobJudge(aa, null, nowz, 0, 30)).stat); try tt.expectEqualStrings("last log line unreadable", (try cj.jobJudge(aa, "junk\n", nowz, 0, 30)).note); try tt.expectEqualStrings("last run exit 3", (try cj.jobJudge(aa, "2026-12-09 08:55:00  exit:3  1ms  $ x\n", nowz, 0, 30)).note);
try tt.expectEqualStrings("stale: last run 31 min ago (limit 30)", (try cj.jobJudge(aa, "2026-12-09 08:29:00  exit:0  1ms  $ x\n", nowz, 0, 30)).note); try tt.expectEqualStrings("gren", (try cj.jobJudge(aa, "2026-12-09 08:30:00  exit:0  1ms  $ x\n", nowz, 0, 30)).stat); try tt.expectEqualStrings("gren", (try cj.jobJudge(aa, "2026-12-09 15:59:00  exit:0  1ms  $ x\n", nowz, 420, 30)).stat); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
