// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Report DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// repo = one row per saved report version (week text YYYY-Www, vers 1..n, body = the plain report, json = the numbers)
pub const STEP = [_][:0]const u8{
\\CREATE TABLE repo(week TEXT NOT NULL, vers INTEGER NOT NULL, time_made INTEGER NOT NULL, body TEXT NOT NULL, json TEXT NOT NULL, PRIMARY KEY(week, vers)) WITHOUT ROWID;
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW repo_fina AS SELECT r.week, r.vers, r.time_made, r.body, r.json FROM repo r WHERE r.vers = (SELECT MAX(vers) FROM repo x WHERE x.week = r.week) ORDER BY r.week DESC;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
