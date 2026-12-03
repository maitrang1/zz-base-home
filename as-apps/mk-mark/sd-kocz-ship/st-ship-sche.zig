// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Database schema and migration for ship.db: orders, history, events
// Flo: open db > check the application id (not ours = FileClash) > migrate to the newest step > stamp the id
// I/O: path + read-only flag + Conf (caller) > open Dbzz
// ===================================================================
const std = @import("std"); const sqli = @import("st-ship-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x73647368, .dbfn = "ship.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE ordr(keyz INTEGER PRIMARY KEY, refz TEXT NOT NULL UNIQUE, plat TEXT NOT NULL, hand TEXT NOT NULL, sku TEXT NOT NULL, rond TEXT NOT NULL, qtyz INTEGER NOT NULL, costz INTEGER NOT NULL, name TEXT NOT NULL DEFAULT '', phon TEXT NOT NULL DEFAULT '', addr TEXT NOT NULL DEFAULT '', carr TEXT NOT NULL DEFAULT '', trak TEXT NOT NULL DEFAULT '', note TEXT NOT NULL DEFAULT '', stat TEXT NOT NULL CHECK(stat IN ('new','pack','ship','dlvd','canc','retn','lost')), cret INTEGER NOT NULL, updt INTEGER NOT NULL) STRICT; CREATE INDEX ordr_cool ON ordr(plat, hand, sku, cret); CREATE INDEX ordr_stat ON ordr(stat, updt); CREATE INDEX ordr_cret ON ordr(cret); CREATE TABLE hist(seqz INTEGER PRIMARY KEY AUTOINCREMENT, ordr INTEGER NOT NULL REFERENCES ordr(keyz), fromz TEXT NOT NULL, toz TEXT NOT NULL, whyz TEXT NOT NULL, timz INTEGER NOT NULL) STRICT; CREATE INDEX hist_ordr ON hist(ordr, seqz); CREATE TABLE evnt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, idkz TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, body TEXT NOT NULL, timz INTEGER NOT NULL, sent INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX evnt_sent ON evnt(sent, seqz);" };
fn idzzOkay(dbzz: *sqli.Dbzz) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; return have; }
pub fn shipOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, conf.sqli_sync_mode); errdefer dbzz.close(); const have = try idzzOkay(&dbzz); if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return shipOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
