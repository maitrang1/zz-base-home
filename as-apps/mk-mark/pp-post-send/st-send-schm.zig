// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Send ledger schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// send = one row per queue item version tried live: pend (written before the post), then sent | fail; qp_mark = 1 once pq-prod-queu took the result; runz = one row per live run
pub const STEP = [_][:0]const u8{
\\CREATE TABLE send(prod_priv TEXT NOT NULL, chan TEXT NOT NULL, vers INTEGER NOT NULL, prod_publ TEXT NOT NULL, stat TEXT NOT NULL, qp_mark INTEGER NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(prod_priv, chan, vers)) WITHOUT ROWID; CREATE INDEX send_stat ON send(stat);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, dues INTEGER NOT NULL, redy INTEGER NOT NULL, bloc INTEGER NOT NULL, sent INTEGER NOT NULL, fail INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW send_fina AS SELECT prod_priv, chan, vers, prod_publ, stat, qp_mark, note, time_made, time_updt FROM send ORDER BY time_updt DESC;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
