// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests: new reader rules reach the stored rows once, and only changed rows are written
// Flo: scratch Zalo store > live sync > empty a price and forget the rules version > sync again > price is back, the next run does nothing
// I/O: .zig-cache/tmp only
// ===================================================================
const std = @import("std"); const clea = @import("st-clea-sqli.zig"); const dicz = @import("st-teen-dict.zig"); const sync = @import("ru-sync-main.zig"); const fx = @import("te-sync-fixt.zig"); const nk = @import("ru-nich-kind.zig");
test "a row read by older rules is read again once; an equal row is not written" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator();
const rawz = try std.fmt.allocPrintSentinel(aa, ".zig-cache/tmp/{s}/raw.db", .{tmpz.sub_path}, 0); const outz = try std.fmt.allocPrintSentinel(aa, ".zig-cache/tmp/{s}/out.db", .{tmpz.sub_path}, 0); const dict = try dicz.dictMake(aa, &.{}, null, 100); var raw = try fx.rawzMake(rawz); defer raw.close();
try fx.lineAdd(&raw, .{ .thre = "t1", .mess = "m1", .text = "Xe Vf9 plus 2024 odo 5v km\nThu anh em 1 t010 btc" }); try fx.lineAdd(&raw, .{ .thre = "t1", .mess = "m2", .text = "Vios 2018 giá 350tr" });
const args: sync.Args = .{ .allo = aa, .iozz = std.testing.io, .srcz = rawz, .outz = outz, .conf = .{}, .dict = &dict, .nich = fx.pick("cars", &.{"t1"}, &fx.CARW), .live = true };
try std.testing.expectEqual(@as(u32, 0), (try sync.syncRun(args)).redo);
{ var out = try clea.Out.open(aa, outz); defer out.close(); try std.testing.expectEqualStrings(nk.RULV, try out.metGet(aa, "rulv")); try out.dbzz.exec("UPDATE extr SET pric_priv=NULL WHERE mess_iden='m1'; UPDATE metz SET valu='0' WHERE keyz='rulv';"); }
try std.testing.expectEqual(@as(u32, 1), (try sync.syncRun(args)).redo); try std.testing.expectEqual(@as(u32, 0), (try sync.syncRun(args)).redo);
var out = try clea.Out.openRo(outz); defer out.close(); var sel = try out.dbzz.prep("SELECT pric_priv FROM extr WHERE mess_iden='m1';"); defer sel.fini(); try std.testing.expect(try sel.step()); try std.testing.expectEqual(@as(i64, 1010000000), sel.colInt(0)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
