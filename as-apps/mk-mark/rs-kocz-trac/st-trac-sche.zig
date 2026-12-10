// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Database schema and migration for trac.db: daily metrics rows and events
// Flo: open db > check the application id (not ours = FileClash) > migrate to the newest step > stamp the id
// I/O: path + read-only flag + Conf (caller) > open Dbzz
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x72737472, .dbfn = "trac.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE metr(keyz INTEGER PRIMARY KEY, plat TEXT NOT NULL, hand TEXT NOT NULL, camp TEXT NOT NULL, dayz INTEGER NOT NULL CHECK(dayz >= 0), view INTEGER NOT NULL DEFAULT 0 CHECK(view >= 0), lead INTEGER NOT NULL DEFAULT 0 CHECK(lead >= 0), ordr INTEGER NOT NULL DEFAULT 0 CHECK(ordr >= 0), cost INTEGER NOT NULL DEFAULT 0 CHECK(cost >= 0), note TEXT NOT NULL DEFAULT '', cret INTEGER NOT NULL, updt INTEGER NOT NULL, UNIQUE(plat, hand, camp, dayz)) STRICT; CREATE INDEX metr_kocz ON metr(plat, hand, camp); CREATE TABLE evnt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, idkz TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, body TEXT NOT NULL, timz INTEGER NOT NULL, sent INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX evnt_sent ON evnt(sent, seqz);" };
fn idzzOkay(dbzz: *sqli.Dbzz) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; return have; }
pub fn tracOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, conf.sqli_sync_mode); errdefer dbzz.close(); const have = try idzzOkay(&dbzz); if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return tracOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
