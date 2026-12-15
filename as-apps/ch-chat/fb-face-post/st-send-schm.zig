// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Post ledger schema, one STEP per version (append only)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// send = one row per post key tried live: pend (written before the post), then sent | fail | skip
pub const STEP = [_][:0]const u8{
\\CREATE TABLE send(keyz TEXT NOT NULL PRIMARY KEY, chan TEXT NOT NULL, name TEXT NOT NULL, url TEXT NOT NULL, stat TEXT NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL, time_updt INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX send_stat ON send(stat);
\\CREATE VIEW send_fina AS SELECT keyz, chan, name, url, stat, note, time_made, time_updt FROM send ORDER BY time_updt DESC;
,
\\ALTER TABLE send ADD COLUMN code TEXT NOT NULL DEFAULT ''; CREATE INDEX send_code ON send(code);
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
