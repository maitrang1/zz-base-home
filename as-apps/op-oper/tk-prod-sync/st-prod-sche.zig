// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Database schema and migration for prod.db: products, receipts, events
// Flo: open db > check the application id (not ours = FileClash) > migrate to the newest step > stamp the id
// I/O: path + read-only flag + Conf (caller) > open Dbzz
// ===================================================================
const std = @import("std"); const sqli = @import("st-prod-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x746b7073, .dbfn = "prod.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE item(keyz INTEGER PRIMARY KEY, skuz TEXT NOT NULL UNIQUE, shop TEXT NOT NULL, titl TEXT NOT NULL, pric INTEGER NOT NULL, stoc INTEGER NOT NULL, note TEXT NOT NULL DEFAULT '', stat TEXT NOT NULL CHECK(stat IN ('live','hide')), vers INTEGER NOT NULL, sync INTEGER NOT NULL DEFAULT 0, cret INTEGER NOT NULL, updt INTEGER NOT NULL) STRICT; CREATE INDEX item_shop ON item(shop, stat, updt); CREATE TABLE rcpt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, item INTEGER NOT NULL REFERENCES item(keyz), refz TEXT NOT NULL, kind TEXT NOT NULL CHECK(kind IN ('okay','fail')), vers INTEGER NOT NULL, remo TEXT NOT NULL DEFAULT '', timz INTEGER NOT NULL, UNIQUE(item, kind, refz)) STRICT; CREATE INDEX rcpt_item ON rcpt(item, kind); CREATE TABLE evnt(seqz INTEGER PRIMARY KEY AUTOINCREMENT, idkz TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, body TEXT NOT NULL, timz INTEGER NOT NULL, sent INTEGER NOT NULL DEFAULT 0) STRICT; CREATE INDEX evnt_sent ON evnt(sent, seqz);" };
fn idzzOkay(dbzz: *sqli.Dbzz) !i64 { const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; return have; }
pub fn prodOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.open(path, only, conf.busy_msec, conf.sqli_sync_mode); errdefer dbzz.close(); const have = try idzzOkay(&dbzz); if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd})); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return prodOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
