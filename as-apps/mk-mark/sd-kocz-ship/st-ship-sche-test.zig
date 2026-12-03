// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-ship-sche: stamp, reopen, foreign file refused
// Flo: temp db files > open twice, open a foreign one > assert
// I/O: temp dir (tests) > pass or fail
// Run: zig build test -Dfile=st-ship-sche-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-ship-fixt.zig"); const sche = @import("st-ship-sche.zig"); const sqli = @import("st-ship-sqli.zig");
const allo = std.testing.allocator;
test "a file db is stamped ours, reopens, and a foreign file is refused" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); const dirz = try fixt.dirOf(allo, &tmpz); defer allo.free(dirz); const path = try fixt.pathZ(allo, dirz, "ship.db"); defer allo.free(path); { var dbzz = try sche.shipOpen(allo, path, false, .{}); defer dbzz.close(); try std.testing.expectEqual(@as(i64, sche.CF.appd), try dbzz.pragGet("PRAGMA application_id;")); try std.testing.expectEqual(@as(i64, 1), try dbzz.verzGetz()); } { var dbzz = try sche.shipOpen(allo, path, false, .{}); defer dbzz.close(); try std.testing.expectEqual(@as(i64, 1), try dbzz.verzGetz()); } { var dbzz = try sche.shipOpen(allo, path, true, .{}); defer dbzz.close(); try std.testing.expectEqual(@as(i64, 0), try dbzz.pragGet("SELECT COUNT(*) FROM ordr;")); }
const forz = try fixt.pathZ(allo, dirz, "other.db"); defer allo.free(forz); { var dbzz = try sqli.Dbzz.open(forz, false, 1000, "FULL"); defer dbzz.close(); try dbzz.exec("PRAGMA application_id=12345;"); } try std.testing.expectError(error.FileClash, sche.shipOpen(allo, forz, false, .{})); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
