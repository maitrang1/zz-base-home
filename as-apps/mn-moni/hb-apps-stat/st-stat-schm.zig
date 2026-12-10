// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Board DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// bord = current state per app or job; evnt = every change (redz, gren, gone; the alert source); runz = one row per live run
pub const STEP = [_][:0]const u8{
\\CREATE TABLE bord(kind TEXT NOT NULL, name TEXT NOT NULL, stat TEXT NOT NULL, note TEXT NOT NULL, time_sinc INTEGER NOT NULL, time_chek INTEGER NOT NULL, PRIMARY KEY(kind, name)) WITHOUT ROWID;
\\CREATE TABLE evnt(rowi INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, name TEXT NOT NULL, stat TEXT NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX evnt_name ON evnt(name);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, gren INTEGER NOT NULL, redz INTEGER NOT NULL, gone INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW bord_fina AS SELECT kind, name, stat, note, time_sinc, time_chek FROM bord ORDER BY CASE stat WHEN 'redz' THEN 0 WHEN 'gren' THEN 1 ELSE 2 END, kind, name;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
