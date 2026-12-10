// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for mark: forgiving public code, private code, typo refused, bad status, same status = no change, dry-run writes nothing, status row + event per kind
// Flo: fixture sources > impo live > mark variants > rows on our DB
// I/O: scratch folder only (te-prod-fixt.zig)
// Run: zig build test -Dfile=ru-mark-main-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-prod-fixt.zig"); const mk = @import("ru-mark-main.zig"); const tt = std.testing;
fn setup(f: *fx.Fx) ![]const u8 { try f.clusAdd("a1", "a1", 10, "mazda", "cx5", 2018, 550_000_000, false); try f.bundAdd("a1", "s1", 10, "Mazda CX5", "done"); _ = try f.impo(true); return f.text("SELECT prod_publ FROM prod;"); }
test "a lowercase spaced public code works; dry-run writes nothing; live writes a status row and an event; same status = no change" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); const publ = try setup(&f); const aa = f.ar.allocator(); const loose = try std.fmt.allocPrint(aa, "{s} {s}", .{ try std.ascii.allocLowerString(aa, publ[0..9]), try std.ascii.allocLowerString(aa, publ[10..]) });
const dry = try f.mark(loose, "live", false); try tt.expect(dry.chng); try tt.expectEqualStrings("draf", try f.text("SELECT stat FROM prod;")); const live = try f.mark(loose, "live", true); try tt.expectEqualStrings(publ, live.prod_publ); try tt.expectEqualStrings("live", try f.text("SELECT stat FROM prod;")); try tt.expectEqual(@as(i64, 1), try f.count("SELECT COUNT(*) FROM evnt WHERE kind='stat' AND valu='live';")); try tt.expectEqual(@as(i64, 1), try f.count("SELECT COUNT(*) FROM stat WHERE whyz='hand';"));
try tt.expect(!(try f.mark(publ, "live", true)).chng); _ = try f.mark(publ, "hide", true); _ = try f.mark(try f.text("SELECT prod_priv FROM prod;"), "sold", true); try tt.expectEqual(@as(i64, 1), try f.count("SELECT COUNT(*) FROM evnt WHERE kind='hide';")); try tt.expectEqual(@as(i64, 1), try f.count("SELECT COUNT(*) FROM evnt WHERE kind='sold' AND valu='hand';")); }
test "refused: a typo in the code, an unknown code, no DB yet, a bad status" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try tt.expectError(error.NoShow, f.mark("cars_2345_6789", "live", true)); const publ = try setup(&f); var typo = try f.ar.allocator().dupe(u8, publ); typo[5] = if (typo[5] == '2') '3' else '2'; try tt.expectError(error.NoShow, f.mark(typo, "live", true)); try tt.expectError(error.NoShow, f.mark("pr_nope", "live", true)); try tt.expectError(error.BadUsage, f.mark(publ, "mrgd", true)); try tt.expectError(error.BadUsage, f.mark(publ, "Live", true)); try tt.expect(mk.statOk("gone")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
