// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Schema and migrations for the one tick database file
// Flo: open file > check application id (ours or empty) > run missing migration steps > stamp application id once
// I/O: path + config (caller) > open Dbzz with tables ready; FileClash if the file is not ours
// ===================================================================
const std = @import("std"); const sqli = @import("st-tick-sqli.zig"); const cfgz = @import("cf-conf-load.zig");
pub const CF = .{ .appd = 0x736c746b, .dire = "tick.db" };
const STEP = [_][:0]const u8{ "CREATE TABLE even(seqz INTEGER PRIMARY KEY AUTOINCREMENT, evid TEXT NOT NULL UNIQUE, chan TEXT NOT NULL CHECK(chan IN ('msgr','zalo','site','mail')), cidz TEXT NOT NULL, kind TEXT NOT NULL CHECK(kind IN ('in','out','done')), whoz TEXT NOT NULL DEFAULT '' CHECK(whoz IN ('','bot','human')), timz INTEGER NOT NULL, runz TEXT NOT NULL DEFAULT '', cret INTEGER NOT NULL) STRICT; CREATE INDEX even_chat ON even(chan, cidz, timz); CREATE INDEX even_timz ON even(timz); CREATE TABLE chat(chan TEXT NOT NULL, cidz TEXT NOT NULL, wait INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(chan, cidz)) STRICT; CREATE INDEX chat_wait ON chat(wait); CREATE TABLE aler(seqz INTEGER PRIMARY KEY AUTOINCREMENT, chan TEXT NOT NULL, cidz TEXT NOT NULL, wait INTEGER NOT NULL, levl INTEGER NOT NULL CHECK(levl IN (1,2,3)), elap INTEGER NOT NULL, targ INTEGER NOT NULL, timz INTEGER NOT NULL, runz TEXT NOT NULL DEFAULT '', UNIQUE(chan, cidz, wait, levl)) STRICT;" };
const STMP = std.fmt.comptimePrint("PRAGMA application_id={d};", .{CF.appd});
pub fn direOpen(allo: std.mem.Allocator, path: [:0]const u8, only: bool, conf: cfgz.Conf) !sqli.Dbzz { var dbzz = try sqli.Dbzz.openMode(path, only, conf.busy_msec, conf.sqli_sync_dire, !std.mem.eql(u8, path, ":memory:")); errdefer dbzz.close(); const have = try dbzz.pragGet("PRAGMA application_id;"); if (have != 0 and have != CF.appd) return error.FileClash; if (only) return dbzz; try dbzz.migr(allo, &STEP); if (have == 0) try dbzz.exec(STMP); return dbzz; }
pub fn memoOpen(allo: std.mem.Allocator, conf: cfgz.Conf) !sqli.Dbzz { return direOpen(allo, ":memory:", false, conf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
