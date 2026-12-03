// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Schema and migrations for the one rule database file
// Flo: open file > check application id (ours or empty) > run missing migration steps > stamp application id once
// I/O: path + config (caller) > open Dbzz with tables ready; FileClash if the file is not ours
// ===================================================================
const std = @import("std"); const sqli = @import("st-rule-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x7270726d, .dire = "rule.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE rule(keyz INTEGER PRIMARY KEY, rulz TEXT NOT NULL, chan TEXT NOT NULL CHECK(chan IN ('msgr','zalo','site')), intn TEXT NOT NULL, kwdz TEXT NOT NULL, nots TEXT NOT NULL DEFAULT '[]', prio INTEGER NOT NULL DEFAULT 0, body TEXT NOT NULL, repl TEXT NOT NULL DEFAULT '[]', stat TEXT NOT NULL CHECK(stat IN ('active','paused')), verz INTEGER NOT NULL DEFAULT 1, cret INTEGER NOT NULL, updt INTEGER NOT NULL, UNIQUE(rulz,chan)) STRICT; CREATE INDEX rule_scan ON rule(chan, stat, prio DESC, rulz); CREATE TABLE serv(seqz INTEGER PRIMARY KEY AUTOINCREMENT, evid TEXT NOT NULL UNIQUE, cidz TEXT NOT NULL DEFAULT '', chan TEXT NOT NULL, matc INTEGER NOT NULL CHECK(matc IN (0,1)), rkey INTEGER NOT NULL, timz INTEGER NOT NULL, runz TEXT NOT NULL DEFAULT '', inpt TEXT NOT NULL, mtxt TEXT NOT NULL DEFAULT '', outp TEXT NOT NULL) STRICT; CREATE INDEX serv_miss ON serv(matc, chan, mtxt); CREATE INDEX serv_rkey ON serv(rkey); CREATE TABLE audi(seqz INTEGER PRIMARY KEY AUTOINCREMENT, keyz INTEGER NOT NULL, actn TEXT NOT NULL, timz INTEGER NOT NULL, runz TEXT NOT NULL DEFAULT '', befo TEXT NOT NULL, afte TEXT NOT NULL) STRICT; CREATE INDEX audi_keyz ON audi(keyz);" };
const STMP = std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd});
pub fn direOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.openMode(path, only, conf.busy_msec, conf.sqli_sync_dire, !std.mem.eql(u8, path, ":memory:")); errdefer dbzz.close(); const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(STMP); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return direOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
