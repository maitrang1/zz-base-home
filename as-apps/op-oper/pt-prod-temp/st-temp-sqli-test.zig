// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for our DB: template load + versions (same, edit, removed row here=0, back to an old hash), item and value upserts (new, upd, same, empty never written), brief, show order
// Flo: :memory: DB > Out calls > rows and counts
// I/O: in-memory SQLite only
// Run: zig build test -Dfile=st-temp-sqli-test.zig
// ===================================================================
const std = @import("std"); const st = @import("st-temp-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing;
const ONE = [_]cfgz.Tmpl{ .{ .name = "bran_name", .grup = "vers", .from = &.{"text"}, .publ = true }, .{ .name = "gear_type", .grup = "engn", .kind = "enum", .allo = &.{ "auto", "manu" }, .from = &.{"shee"}, .publ = true } };
const TWO = [_]cfgz.Tmpl{.{ .name = "bran_name", .grup = "vers", .from = &.{"text"}, .publ = true, .desc = "brand" }};
const ITEM: st.Item = .{ .iden = "old-00000001", .sorc = "old", .oldc = "zal-car00000001c", .file = "/x/a.txt", .shaz = "aa", .fold = "main", .post = "261015_153209", .last = "", .twin = 1 };
test "template: new, same, edit (new version, removed row here=0), back to the first hash reuses its version" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); var out = try st.Out.openMem(aa); defer out.close();
const frst = try out.tmplLoad(aa, &ONE, 10); try tt.expectEqual(st.Chng.new, frst.chng); try tt.expectEqual(@as(i64, 1), frst.vers); try tt.expectEqual(@as(u32, 2), frst.rowz); const same = try out.tmplLoad(aa, &ONE, 11); try tt.expectEqual(st.Chng.same, same.chng); try tt.expectEqual(@as(i64, 1), same.vers);
const edit = try out.tmplLoad(aa, &TWO, 12); try tt.expectEqual(st.Chng.upd, edit.chng); try tt.expectEqual(@as(i64, 2), edit.vers); try tt.expectEqual(@as(u32, 2), edit.rowz); var b = try out.brief(aa); try tt.expectEqual(@as(i64, 1), b.tmpl); try tt.expectEqual(@as(i64, 2), b.vers);
const back = try out.tmplLoad(aa, &ONE, 13); try tt.expectEqual(@as(i64, 1), back.vers); b = try out.brief(aa); try tt.expectEqual(@as(i64, 2), b.tmpl); try tt.expectEqual(@as(i64, 2), b.tmpl_publ); }
test "items and values: new, same, upd; an empty value never wipes; show in template order" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); var out = try st.Out.openMem(aa); defer out.close(); _ = try out.tmplLoad(aa, &ONE, 1);
try tt.expectEqual(st.Chng.new, try out.itemPut(ITEM, 1)); try tt.expectEqual(st.Chng.same, try out.itemPut(ITEM, 2)); var moved = ITEM; moved.fold = "off"; try tt.expectEqual(st.Chng.upd, try out.itemPut(moved, 3)); try tt.expectEqualStrings("aa", (try out.itemShaz(aa, ITEM.iden)).?); try tt.expect((try out.itemShaz(aa, "old-9")) == null);
try tt.expectEqual(st.Chng.new, try out.valuPut(ITEM.iden, "gear_type", "auto", "old", 1)); try tt.expectEqual(st.Chng.new, try out.valuPut(ITEM.iden, "bran_name", "Mazda", "old", 1)); try tt.expectEqual(st.Chng.same, try out.valuPut(ITEM.iden, "gear_type", "auto", "old", 2)); try tt.expectEqual(st.Chng.upd, try out.valuPut(ITEM.iden, "gear_type", "manu", "old", 3)); try tt.expectEqual(st.Chng.same, try out.valuPut(ITEM.iden, "gear_type", "", "old", 4));
const shw = (try out.show(aa, ITEM.iden)).?; try tt.expectEqual(@as(usize, 2), shw.valu.len); try tt.expectEqualStrings("bran_name", shw.valu[0].name); try tt.expectEqualStrings("manu", shw.valu[1].valu); try tt.expectEqualStrings("off", shw.item.fold); try tt.expect((try out.show(aa, "old-9")) == null); const b = try out.brief(aa); try tt.expectEqual(@as(i64, 1), b.item_off); try tt.expectEqual(@as(i64, 2), b.valu); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
