// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Database schema and migration for scor.db: one row per creator, events
// Flo: open db > check the application id (not ours = FileClash) > migrate to the newest step > stamp the id
// I/O: path + read-only flag + Conf (caller) > open Dbzz
// ===================================================================
const std = @import("std"); const sqli = @import("st-scor-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x666b7363, .dbfn = "scor.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE fake(keyz INTEGER PRIMARY KEY, plat TEXT NOT NULL, hand TEXT NOT NULL, foll INTEGER NOT NULL DEFAULT -1, folg INTEGER NOT NULL DEFAULT -1, post INTEGER NOT NULL DEFAULT -1, acct INTEGER NOT NULL DEFAULT -1, like INTEGER NOT NULL DEFAULT -1, comm INTEGER NOT NULL DEFAULT -1, uniq INTEGER NOT NULL DEFAULT -1 CHECK(uniq <= 100), spam INTEGER NOT NULL DEFAULT -1 CHECK(spam <= 100), grow INTEGER NOT NULL DEFAULT -1, bio INTEGER NOT NULL DEFAULT -1 CHECK(bio <= 1), pic INTEGER NOT NULL DEFAULT -1 CHECK(pic <= 1), note TEXT NOT NULL DEFAULT '', scor INTEGER NOT NULL CHECK(scor BETWEEN 0 AND 100), verd TEXT NOT NULL CHECK(verd IN ('clea','warn','risk','unkn')), know INTEGER NOT NULL, reas TEXT NOT NULL DEFAULT '', cret INTEGER NOT NULL, updt INTEGER NOT NULL, UNIQUE(plat, hand)) STRICT; CREATE INDEX fake_verd ON fake(verd, scor); CREATE TABLE evnt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, idkz TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, body TEXT NOT NULL, timz INTEGER NOT NULL, sent INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX evnt_sent ON evnt(sent, seqz);" };
fn idzzOkay(dbzz: *sqli.Dbzz) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; return have; }
pub fn scorOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, conf.sqli_sync_mode); errdefer dbzz.close(); const have = try idzzOkay(&dbzz); if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return scorOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
