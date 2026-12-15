// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the car export: full car, blank fields, dry-run
// Flo: fixture > fill pm columns > join live > carOf > save
// I/O: scratch folder only
// Run: zig build test -Dfile=ru-cars-expo-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-join-fixt.zig"); const expo = @import("ru-cars-expo.zig"); const sqli = @import("st-stor-sqli.zig"); const tt = std.testing; const eq = tt.expectEqual;
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
test "a full car exports clean; a car with blanks names them, notes the sheet, and only live writes" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); const aa = f.ar.allocator();
try f.sql(try f.pathOf("pm"), "UPDATE prod SET odom_kmet=30000, cond_name='Good', loca_name='TP.HCM' WHERE prod_priv='p1'; UPDATE prod SET spec_iden='kia|ray' WHERE prod_priv='p2';"); try f.sql(try f.pathOf("pt"), "CREATE TABLE spev(spec_iden TEXT, name TEXT, valu TEXT); INSERT INTO spev VALUES('kia|ray','gear_type','manu');"); _ = try f.run(true);
var dbzz = try sqli.Db.openRo(f.dirz.outz); defer dbzz.close(); const sale: []const []const u8 = f.conf.sale_stat;
var one = try expo.carOf(aa, &dbzz, "c 1", sale); try eq(@as(usize, 0), one.miss.len); try eq(@as(usize, 1), one.media.len); try tt.expect(has(one.form, "BRAND: Kia\n") and has(one.form, "ODO_KM: 30000\n") and has(one.form, "BODY_STYLE: Hatchback\n") and has(one.form, "TRANSMISSION: Automatic\n") and has(one.form, "LOCATION: TP.HCM\n")); try tt.expectEqualStrings("Kia Morning\n\nnice\n", one.text); try tt.expect(!has(one.form, "Secret"));
try expo.save(aa, tt.io, f.dirz.data, &one, false); try tt.expect(!one.saved and !f.has(one.dir)); try expo.save(aa, tt.io, f.dirz.data, &one, true); try tt.expect(one.saved and f.has(try std.fs.path.join(aa, &.{ one.dir, "carz.txt" })));
const two = try expo.carOf(aa, &dbzz, "C_2", sale); try tt.expect(has(two.form, "# the spec sheet says Manual: not proven, check the car\nTRANSMISSION:\n")); const miss = try std.mem.join(aa, " ", two.miss); try tt.expect(has(miss, "TRANSMISSION") and has(miss, "ODO_KM") and has(miss, "text"));
try tt.expectError(error.NoCar, expo.carOf(aa, &dbzz, "C_3", sale)); try tt.expectError(error.NoCar, expo.carOf(aa, &dbzz, "zzz", sale)); try tt.expect(!expo.safeCode("../x")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
