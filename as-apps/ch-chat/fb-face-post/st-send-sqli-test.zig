// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the post ledger: states, counts, foreign DB
// Flo: scratch DB > add, set, list > typed errors
// I/O: scratch folder under .zig-cache/tmp only
// Run: zig build test -Dfile=st-send-sqli-test.zig
// ===================================================================
const std = @import("std"); const tt = std.testing; const eq = tt.expectEqual; const eqs = tt.expectEqualStrings; const fx = @import("te-send-fixt.zig"); const st = @import("st-send-sqli.zig"); const sq = @import("st-stor-sqli.zig");
test "pend, result, list, counts; read-only open" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); const aa = f.ar.allocator(); try std.Io.Dir.cwd().createDirPath(tt.io, f.dirz.data); { var out = try st.Out.open(aa, f.dirz.outz); defer out.close(); try out.pendAdd("k1", "grou", "A", "/groups/a", 10); try eq(@as(i64, 1), try out.pendCount()); try out.statSet("k1", "skip", "why", 20); try eq(@as(i64, 20), try out.skipLast()); try out.pendAdd("k1", "grou", "A", "/groups/a", 30); try eqs("pend", (try out.find(aa, "k1")).?.stat); try out.statSet("k1", "sent", "", 40); try tt.expect((try out.find(aa, "zz")) == null); try eq(@as(usize, 1), (try out.list(aa, "", 10)).len); try eq(@as(usize, 0), (try out.list(aa, "fail", 10)).len); } var ro = try st.Out.openRo(f.dirz.outz); defer ro.close(); try eq(@as(i64, 1), (try ro.brief()).sent); try eq(@as(i64, 40), (try ro.brief()).last); }
test "another app's DB is refused and left alone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); const aa = f.ar.allocator(); try std.Io.Dir.cwd().createDirPath(tt.io, f.dirz.data); { var db = try sq.Db.open(f.dirz.outz); defer db.close(); try db.exec("CREATE TABLE other(x);"); } try tt.expectError(error.OutSchema, st.Out.open(aa, f.dirz.outz)); try tt.expectError(error.OutSchema, st.Out.openRo(f.dirz.outz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
