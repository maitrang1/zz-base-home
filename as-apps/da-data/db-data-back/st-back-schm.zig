// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Backup log DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// copz = one row per DB tried live (stat okay | fail + note); rotz = one row per old set moved to the trash; runz = one row per live run
pub const STEP = [_][:0]const u8{
\\CREATE TABLE copz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, sett TEXT NOT NULL, rela TEXT NOT NULL, stat TEXT NOT NULL, size INTEGER NOT NULL, msec INTEGER NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX copz_sett ON copz(sett);
\\CREATE TABLE rotz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, sett TEXT NOT NULL, stat TEXT NOT NULL, toto_path TEXT NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, sett TEXT NOT NULL, foun INTEGER NOT NULL, okay INTEGER NOT NULL, fail INTEGER NOT NULL, skip INTEGER NOT NULL, byte INTEGER NOT NULL, rotd INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW copz_fina AS SELECT rowi, sett, rela, stat, size, msec, note, time_made FROM copz ORDER BY rowi DESC;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
