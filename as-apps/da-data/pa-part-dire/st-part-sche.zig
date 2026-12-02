// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Schema and migrations for the directory file and each partner file
// Flo: open file > check application id (ours or empty) > run missing migration steps > stamp application id
// I/O: path + config (caller) > open Dbzz with tables ready; FileClash if the file is not ours
// ===================================================================
const std = @import("std"); const sqli = @import("st-part-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x70617264, .appu = 0x70617274, .dire = "dire.db" };
const STED = [_][:0]const u8{ "CREATE TABLE part(keyz INTEGER PRIMARY KEY, pubi TEXT NOT NULL UNIQUE, emal TEXT NOT NULL, emky TEXT NOT NULL UNIQUE, canv INTEGER NOT NULL DEFAULT 1, name TEXT NOT NULL DEFAULT '', meta TEXT NOT NULL DEFAULT '{}', stat TEXT NOT NULL CHECK(stat IN ('pending','active','suspended','deleted')), host TEXT NOT NULL DEFAULT '', verz INTEGER NOT NULL DEFAULT 1, cret INTEGER NOT NULL, updt INTEGER NOT NULL) STRICT; CREATE INDEX part_stat ON part(stat, keyz); CREATE TABLE audi(seqz INTEGER PRIMARY KEY AUTOINCREMENT, keyz INTEGER NOT NULL, actn TEXT NOT NULL, timz INTEGER NOT NULL, runz TEXT NOT NULL DEFAULT '', befo TEXT NOT NULL, afte TEXT NOT NULL) STRICT; CREATE INDEX audi_keyz ON audi(keyz);" };
const STEU = [_][:0]const u8{ "CREATE TABLE info(pubi TEXT PRIMARY KEY, cret INTEGER NOT NULL) STRICT;" };
fn idzzOkay(dbzz: *sqli.Dbzz, want: i64) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != want) return error.FileClash; return have; }
fn openAny(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf, sync: []const u8, want: i64, steps: []const [:0]const u8, stmp: [:0]const u8) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, sync); errdefer dbzz.close(); const have = try idzzOkay(&dbzz, want); if (only) return dbzz; try dbzz.migr(allo, steps); if (have == 0) try dbzz.exec(stmp); return dbzz; }
pub fn direOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { return openAny(allo, path, only, conf, conf.sqli_sync_dire, CF.appd, &STED, std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); }
pub fn userOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { return openAny(allo, path, only, conf, conf.sqli_sync_file, CF.appu, &STEU, std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appu})); }
pub fn userMake(path: [:0]const u8, conf: cfgz.Conf, idzz: []const u8, nowz: i64) !void { var dbzz = try sqli.Dbzz.openMode(path, false, conf.busy_msec, conf.sqli_sync_file, false); defer dbzz.close(); const have = try idzzOkay(&dbzz, CF.appu); if (have != 0) return error.FileClash; if (try dbzz.verzGetz() != 0) return error.FileClash; try dbzz.begi(); errdefer dbzz.roll(); try dbzz.exec(STEU[0]); try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appu})); try dbzz.exec("PRAGMA user_version=1;"); var stmt = try dbzz.prep("INSERT INTO info(pubi,cret) VALUES(?1,?2);"); defer stmt.fini(); try stmt.bindText(1, idzz); try stmt.bindIntz(2, nowz); _ = try stmt.step(); try dbzz.comm(); }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return direOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
