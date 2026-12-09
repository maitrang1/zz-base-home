// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Database schema and migration for flas.db: deals, receipts, events
// Flo: open db > check the application id (not ours = FileClash) > migrate to the newest step > stamp the id
// I/O: path + read-only flag + Conf (caller) > open Dbzz
// ===================================================================
const std = @import("std"); const sqli = @import("st-flas-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x68736673, .dbfn = "flas.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE deal(keyz INTEGER PRIMARY KEY, dcod TEXT NOT NULL UNIQUE, skuz TEXT NOT NULL, chan TEXT NOT NULL, bpri INTEGER NOT NULL, dpri INTEGER NOT NULL, star INTEGER NOT NULL, endz INTEGER NOT NULL, note TEXT NOT NULL DEFAULT '', stat TEXT NOT NULL CHECK(stat IN ('plan','live','done','miss','canc')), strt INTEGER NOT NULL DEFAULT 0, stpd INTEGER NOT NULL DEFAULT 0, cret INTEGER NOT NULL, updt INTEGER NOT NULL, UNIQUE(skuz, chan, star), CHECK(endz > star), CHECK(dpri < bpri)) STRICT; CREATE INDEX deal_stat ON deal(stat, star); CREATE INDEX deal_slot ON deal(skuz, chan, stat); CREATE TABLE rcpt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, deal INTEGER NOT NULL REFERENCES deal(keyz), refz TEXT NOT NULL, phas TEXT NOT NULL CHECK(phas IN ('start','stop')), kind TEXT NOT NULL CHECK(kind IN ('okay','fail')), remo TEXT NOT NULL DEFAULT '', timz INTEGER NOT NULL, UNIQUE(deal, phas, kind, refz)) STRICT; CREATE INDEX rcpt_deal ON rcpt(deal, phas, kind); CREATE TABLE evnt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, idkz TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, body TEXT NOT NULL, timz INTEGER NOT NULL, sent INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX evnt_sent ON evnt(sent, seqz);" };
fn idzzOkay(dbzz: *sqli.Dbzz) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; return have; }
pub fn flasOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, conf.sqli_sync_mode); errdefer dbzz.close(); const have = try idzzOkay(&dbzz); if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return flasOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
