// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Database schema and migration for trac.db: code mirror, orders, matches, inbox memory, events
// Flo: open db > check the application id (not ours = FileClash) > migrate to the newest step > stamp the id
// I/O: path + read-only flag + Conf (caller) > open Dbzz
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x6c6b7274, .dbfn = "trac.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE code(keyz INTEGER PRIMARY KEY, codz TEXT NOT NULL UNIQUE, plat TEXT NOT NULL, hand TEXT NOT NULL, camp TEXT NOT NULL, rfer INTEGER NOT NULL, refe INTEGER NOT NULL, stat TEXT NOT NULL CHECK(stat IN ('act','ret')), updt INTEGER NOT NULL, rett INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX code_stat ON code(stat, updt); CREATE TABLE ordr(keyz INTEGER PRIMARY KEY AUTOINCREMENT, ordz TEXT NOT NULL UNIQUE, codz TEXT NOT NULL, cust TEXT NOT NULL, amnt INTEGER NOT NULL, timz INTEGER NOT NULL, matc TEXT NOT NULL CHECK(matc IN ('pend','conf','unkn','retd')) DEFAULT 'pend') STRICT; CREATE INDEX ordr_matc ON ordr(matc, timz); CREATE INDEX ordr_codz ON ordr(codz); CREATE TABLE seen(idkz TEXT PRIMARY KEY, kind TEXT NOT NULL, timz INTEGER NOT NULL) STRICT; CREATE TABLE inbf(path TEXT PRIMARY KEY, size INTEGER NOT NULL, timz INTEGER NOT NULL) STRICT; CREATE TABLE evnt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, idkz TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, body TEXT NOT NULL, timz INTEGER NOT NULL, sent INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX evnt_sent ON evnt(sent, seqz);" };
fn idzzOkay(dbzz: *sqli.Dbzz) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; return have; }
pub fn tracOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, conf.sqli_sync_mode); errdefer dbzz.close(); const have = try idzzOkay(&dbzz); if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return tracOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
