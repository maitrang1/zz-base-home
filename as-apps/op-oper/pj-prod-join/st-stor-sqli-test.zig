// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: SQLite wrapper tests: bind and read back; a source attached with mode=ro cannot be written
// Flo: memory DB > statement round trip; scratch file > attach read-only > write refused
// I/O: scratch folder only
// Run: zig build test -Dfile=st-stor-sqli-test.zig
// ===================================================================
const std = @import("std"); const sqli = @import("st-stor-sqli.zig");
const tt = std.testing;
test "bind, step and read back" { var dbzz = try sqli.Db.open(":memory:"); defer dbzz.close(); try dbzz.exec("CREATE TABLE abcd(name TEXT, numb INTEGER);"); var put = try dbzz.prep("INSERT INTO abcd VALUES(?1, ?2);"); defer put.fini(); try put.bindText(1, "một"); try put.bindInt(2, 7); _ = try put.step(); var get = try dbzz.prep("SELECT name, numb FROM abcd;"); defer get.fini(); try tt.expect(try get.step()); try tt.expectEqualStrings("một", get.colText(0)); try tt.expectEqual(@as(i64, 7), get.colInt(1)); }
test "a mode=ro attach reads and refuses writes" { var tmp = tt.tmpDir(.{}); defer tmp.cleanup(); var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{tmp.sub_path});
const src = try std.fmt.allocPrintSentinel(aa, "{s}/s.db", .{root}, 0); { var one = try sqli.Db.open(src); defer one.close(); try one.exec("CREATE TABLE abcd(numb INTEGER); INSERT INTO abcd VALUES(5);"); }
var main = try sqli.Db.openUri(":memory:"); defer main.close(); try main.exec(try std.fmt.allocPrintSentinel(aa, "ATTACH DATABASE 'file:{s}?mode=ro' AS srcz;", .{src}, 0)); try main.exec("CREATE TABLE copy AS SELECT * FROM srcz.abcd;"); try tt.expectError(error.SqliExec, main.exec("INSERT INTO srcz.abcd VALUES(6);")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
