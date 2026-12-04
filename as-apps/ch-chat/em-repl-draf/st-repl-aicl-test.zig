// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-repl-aicl: attempts counted per UTC day, failed attempts count too
// Flo: memory db > insert attempts across a day edge > assert counts
// I/O: memory db (tests) > pass or fail
// Run: zig build test -Dfile=st-repl-aicl-test.zig
// ===================================================================
const std = @import("std"); const aicl = @import("st-repl-aicl.zig"); const fixt = @import("te-repl-fixt.zig"); const T = std.testing;
test "today counts only this UTC day, ok or not" { var dbzz = try fixt.memo(T.allocator); defer dbzz.close(); const day = aicl.dayStart(fixt.BASE); try T.expectEqual(@as(i64, 0), @mod(day, aicl.DAYZ)); try aicl.insert(&dbzz, "a", "clau", true, day - 1, "r"); try aicl.insert(&dbzz, "b", "clau", true, day, "r"); try aicl.insert(&dbzz, "c", "-", false, day + aicl.DAYZ - 1, "r"); try aicl.insert(&dbzz, "d", "llam", true, day + aicl.DAYZ, "r"); try T.expectEqual(@as(i64, 2), try aicl.countToday(&dbzz, day + 5)); try T.expectEqual(@as(i64, 1), try aicl.countToday(&dbzz, day - 5)); try T.expectEqual(@as(i64, 4), try aicl.countAll(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
