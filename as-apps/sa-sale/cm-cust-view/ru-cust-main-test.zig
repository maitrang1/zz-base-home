// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for one view build on fake sources: dry-run saves nothing; live rows (phone link, name link, stranger, deleted partner and 'me' left out); re-run replaces, a person gone from the sources drops out of the view but keeps its row; missing or unknown sources; foreign view DB
// Flo: fixture > direPut + storePut > runz (dry, live) > Resu + counts on the view DB
// I/O: scratch folder only
// Run: zig build test -Dfile=ru-cust-main-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-cust-fixt.zig"); const sq = @import("st-stor-sqli.zig"); const tt = std.testing; const eq = tt.expectEqual; const es = tt.expectEqualStrings;
fn fileHas(path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(tt.io, path, .{}) catch return false; return true; }
test "dry-run saves nothing; live: 2 linked partners, 1 stranger; deleted partner and 'me' left out" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.direPut(); try f.storePut(2); const dry = try f.runz(false, 10); try eq(@as(usize, 2), dry.both); try eq(@as(usize, 1), dry.phon); try eq(@as(usize, 1), dry.name); try eq(@as(usize, 0), dry.part); try eq(@as(usize, 1), dry.zalo); try tt.expect(!fileHas(f.dirz.outz));
try es("pa_one", dry.rows[0].iden); try es("u1", dry.rows[0].zalo_from); try eq(@as(i64, 2), dry.rows[0].msgz); try es("+84…678", dry.rows[0].phon_mask); try es("za-a1-u3", dry.rows[2].iden); try eq(@as(i64, 1), dry.rows[2].dmzz);
_ = try f.runz(true, 10); try eq(@as(i64, 3), try f.cntz("SELECT COUNT(*) FROM cust_fina;")); try eq(@as(i64, 0), try f.cntz("SELECT COUNT(*) FROM cust WHERE iden LIKE '%me' OR iden='pa_gone';")); try eq(@as(i64, 1), try f.cntz("SELECT COUNT(*) FROM runz;")); try eq(@as(i64, 0), try f.cntz("SELECT COUNT(*) FROM cust WHERE phon_mask LIKE '%345%';")); }
test "re-run replaces; a sender gone from the store leaves the view but keeps its row" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.direPut(); try f.storePut(2); _ = try f.runz(true, 10); { var db = try sq.Db.open(f.dirz.mess); defer db.close(); try db.exec("DELETE FROM mess WHERE from_iden='u3';"); } _ = try f.runz(true, 20);
try eq(@as(i64, 2), try f.cntz("SELECT COUNT(*) FROM cust_fina;")); try eq(@as(i64, 3), try f.cntz("SELECT COUNT(*) FROM cust;")); try eq(@as(i64, 10), try f.cntz("SELECT time_seen FROM cust WHERE iden='za-a1-u3';")); try eq(@as(i64, 2), try f.cntz("SELECT COUNT(*) FROM runz;")); }
test "directory missing = NoDire; store missing = NoMess; old store = MessSchema; no part table = DireSchema; foreign view DB = OutSchema" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try tt.expectError(error.NoDire, f.runz(false, 1)); try f.direPut(); try tt.expectError(error.NoMess, f.runz(false, 1)); try f.storePut(1); try tt.expectError(error.MessSchema, f.runz(false, 1));
var g: fx.Fx = undefined; try g.init(); defer g.deinit(); { var db = try sq.Db.open(g.dirz.dire); defer db.close(); try db.exec("CREATE TABLE other(x);"); } try tt.expectError(error.DireSchema, g.runz(false, 1));
var h: fx.Fx = undefined; try h.init(); defer h.deinit(); try h.direPut(); try h.storePut(2); try std.Io.Dir.cwd().createDirPath(tt.io, h.dirz.data); { var db = try sq.Db.open(h.dirz.outz); defer db.close(); try db.exec("CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID; INSERT INTO metz VALUES('prof','other-app');"); } try tt.expectError(error.OutSchema, h.runz(true, 1)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
