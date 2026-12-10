// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for chek on a seeded scratch DB: not built = 1 gap, clean = 0, a here=0 item is skipped, template edit, orphan field, private value, value not allowed
// Flo: fixture seed > chekRun > gaps by kind
// I/O: scratch data root only
// Run: zig build test -Dfile=ru-temp-chek-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-temp-fixt.zig"); const ck = @import("ru-temp-chek.zig"); const cfgz = @import("cf-conf-load.zig"); const sq = @import("st-stor-sqli.zig"); const st = @import("st-temp-sqli.zig");
const tt = std.testing; const eq = tt.expectEqual;
fn chek(f: *fx.Fx) !ck.Chek { return ck.chekRun(.{ .allo = f.ar.allocator(), .iozz = tt.io, .conf = f.conf, .nich = "cars", .dirs = f.dirz }); }
test "not built = 1 base gap; seeded = 0 gaps, here=0 item skipped, counts live items only" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); const none = try chek(&f); try tt.expect(!none.built); try eq(@as(u32, 1), none.miss); try tt.expectEqualStrings("base", none.find[0].kind);
try f.seed(); const good = try chek(&f); try tt.expect(good.built); try eq(@as(u32, 0), good.miss); try eq(@as(i64, 2), good.item); try eq(@as(i64, 4), good.valu); }
test "a template edit after the save = tmpl gap" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); var nich = f.nich(); const rows = try f.ar.allocator().dupe(cfgz.Tmpl, nich.tmpl_list); rows[0].desc = "edited"; nich.tmpl_list = rows; try f.conf.nich_list.map.put(f.ar.allocator(), "cars", nich); const gap = try chek(&f); try eq(@as(u32, 1), gap.miss); try tt.expectEqualStrings("tmpl", gap.find[0].kind); }
test "orphan field, private value, enum value not allowed: one gap each" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); try f.rawValu("old-00000001", "zzzz_zzzz", "x"); try f.rawValu("old-00000001", "sell_phon", "0909123456"); try f.rawValu("old-00000002", "gear_type", "Tiptronic");
const gap = try chek(&f); try eq(@as(u32, 3), gap.miss); var kinds: [3][]const u8 = undefined; for (gap.find, 0..) |one, ix| kinds[ix] = one.kind; try tt.expectEqualStrings("fild", kinds[0]); try tt.expectEqualStrings("priv", kinds[1]); try tt.expectEqualStrings("allo", kinds[2]); }
test "spec gaps: field outside spec_fild, enum not allowed, no URL, value or link with no sheet (written with foreign keys off)" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); { var db = try sq.Db.open(f.dirz.outz); defer db.close();
try db.exec("PRAGMA foreign_keys=OFF; INSERT INTO spec VALUES('kia|k3|base|2020','kia','k3','base',2020,'https://a',1,1),('kia|k5|base|2020','kia','k5','base',2020,'',1,1); INSERT INTO spev VALUES('kia|k3|base|2020','seat_coun','5',1),('kia|k3|base|2020','odom_kmzz','9',1),('kia|k3|base|2020','gear_type','tipt',1),('gone|x|base|2020','seat_coun','5',1); INSERT INTO spmp VALUES('pa_1','c1','none|x|base|2020',0,1,1);"); }
const gap = try chek(&f); try eq(@as(i64, 2), gap.spec); try eq(@as(i64, 4), gap.spev); try eq(@as(u32, 5), gap.miss); var kinds: [5][]const u8 = undefined; for (gap.find, 0..) |one, ix| kinds[ix] = one.kind; for ([_][]const u8{ "spfd", "spal", "spsr", "spor", "spmp" }, 0..) |want, ix| try tt.expectEqualStrings(want, kinds[ix]); }
test "a schema-1 DB: no spec checks, no error" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try std.Io.Dir.cwd().createDirPath(tt.io, f.dirz.data); { var db = try sq.Db.open(f.dirz.outz); defer db.close(); try db.exec(st.STEP[0]); try db.exec("PRAGMA user_version=1;"); } const old = try chek(&f); try tt.expect(old.built); try eq(@as(i64, 0), old.spec); }
test "niche not in conf = NoNich" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try tt.expectError(error.NoNich, ck.chekRun(.{ .allo = f.ar.allocator(), .iozz = tt.io, .conf = f.conf, .nich = "bike", .dirs = f.dirz })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
