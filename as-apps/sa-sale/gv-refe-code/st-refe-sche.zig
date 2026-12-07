// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Database schema and migration for refe.db: codes, usage rows, events
// Flo: open db > check the application id (not ours = FileClash) > migrate to the newest step > stamp the id
// I/O: path + read-only flag + Conf (caller) > open Dbzz
// ===================================================================
const std = @import("std"); const sqli = @import("st-refe-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x67767263, .dbfn = "refe.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE code(keyz INTEGER PRIMARY KEY, codz TEXT NOT NULL UNIQUE, plat TEXT NOT NULL, hand TEXT NOT NULL, camp TEXT NOT NULL, rfer INTEGER NOT NULL, refe INTEGER NOT NULL, note TEXT NOT NULL DEFAULT '', stat TEXT NOT NULL CHECK(stat IN ('act','ret')), cret INTEGER NOT NULL, updt INTEGER NOT NULL, rett INTEGER NOT NULL DEFAULT 0) STRICT; CREATE UNIQUE INDEX code_act ON code(plat, hand, camp) WHERE stat='act'; CREATE INDEX code_stat ON code(stat, updt); CREATE TABLE usez(seqz INTEGER PRIMARY KEY AUTOINCREMENT, code INTEGER NOT NULL REFERENCES code(keyz), refz TEXT NOT NULL, kind TEXT NOT NULL CHECK(kind IN ('clik','sign','ordr','retn')), qtyz INTEGER NOT NULL, amnt INTEGER NOT NULL, timz INTEGER NOT NULL, UNIQUE(code, kind, refz)) STRICT; CREATE INDEX usez_code ON usez(code, kind); CREATE TABLE evnt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, idkz TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, body TEXT NOT NULL, timz INTEGER NOT NULL, sent INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX evnt_sent ON evnt(sent, seqz);" };
fn idzzOkay(dbzz: *sqli.Dbzz) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; return have; }
pub fn refeOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, conf.sqli_sync_mode); errdefer dbzz.close(); const have = try idzzOkay(&dbzz); if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return refeOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
