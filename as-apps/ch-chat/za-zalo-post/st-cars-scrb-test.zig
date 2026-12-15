// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the cars text swap
// Flo: fake scrb DB + fake sort DB (fake codes and text) > filt > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=st-cars-scrb-test.zig
// ===================================================================
const std = @import("std"); const scrb = @import("st-cars-scrb.zig"); const cars = @import("st-cars-rawz.zig"); const sqli = @import("st-post-sqli.zig"); const T = std.testing;
fn mk(allo: std.mem.Allocator, tmpz: *T.TmpDir, name: []const u8, sqlz: [:0]const u8) ![:0]const u8 { const path = try std.fmt.allocPrintSentinel(allo, ".zig-cache/tmp/{s}/{s}", .{ tmpz.sub_path, name }, 0); var dbzz = try sqli.Dbzz.open(path, false, 1000, "OFF"); defer dbzz.close(); try dbzz.exec(sqlz); return path; }
test "only sorted cars with an ok copy stay, and they carry the copy, not the sale text" { var tmpz = T.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(T.allocator); defer ar.deinit(); const aa = ar.allocator();
const paths: scrb.Paths = .{ .scrb = try mk(aa, &tmpz, "scrb.db", "CREATE TABLE scrb(code TEXT, inkey TEXT, text TEXT, stat TEXT, why TEXT, time_made INTEGER);INSERT INTO scrb VALUES('c1','k','clean one','ok','ai',1),('c2','k','clean two','ok','ai',1),('c3','k','held three','held','ai',1),('c5','k','','ok','rule',1);"), .sort = try mk(aa, &tmpz, "sort.db", "CREATE TABLE memb_fina(prod_publ TEXT, cate TEXT, valu TEXT);INSERT INTO memb_fina VALUES('c1','brand','vinfast'),('c1','model','vf3'),('c3','brand','vinfast'),('c4','brand','vinfast'),('c5','brand','vinfast');") };
const rows = [_]cars.Row{ .{ .code = "c1", .text = "old sale text with a phone" }, .{ .code = "c2", .text = "old two" }, .{ .code = "c3", .text = "old three" }, .{ .code = "c4", .text = "old four" }, .{ .code = "c5", .text = "old five" } };
const got = try scrb.filt(aa, paths, 1000, &rows); try T.expectEqual(@as(usize, 1), got.len); try T.expectEqualStrings("c1", got[0].code); try T.expectEqualStrings("clean one", got[0].text); }
test "a missing scrb or sort DB is NoSource" { var tmpz = T.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(T.allocator); defer ar.deinit(); const aa = ar.allocator(); const okay = try mk(aa, &tmpz, "sort.db", "CREATE TABLE memb_fina(prod_publ TEXT);"); const none = try std.fmt.allocPrintSentinel(aa, ".zig-cache/tmp/{s}/none.db", .{tmpz.sub_path}, 0); try T.expectError(error.NoSource, scrb.filt(aa, .{ .scrb = none, .sort = okay }, 1000, &.{})); try T.expectError(error.NoSource, scrb.filt(aa, .{ .scrb = okay, .sort = none }, 1000, &.{})); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
