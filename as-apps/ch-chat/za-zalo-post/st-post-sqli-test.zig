// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the SQLite wrapper
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=st-post-sqli-test.zig
// ===================================================================
const std = @import("std"); const sqli = @import("st-post-sqli.zig"); const T = std.testing;
test "migrations run once and a unique clash is reported" { var dbzz = try sqli.Dbzz.open(":memory:", false, 100, "FULL"); defer dbzz.close(); const steps = [_][:0]const u8{"CREATE TABLE t(k TEXT PRIMARY KEY);"}; try dbzz.migr(T.allocator, &steps); try dbzz.migr(T.allocator, &steps); try T.expectEqual(@as(i64, 1), try dbzz.verzGetz()); try dbzz.exec("INSERT INTO t VALUES('a');"); try T.expectError(error.SqliExec, dbzz.exec("INSERT INTO t VALUES('a');")); try T.expect(dbzz.uniq()); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
