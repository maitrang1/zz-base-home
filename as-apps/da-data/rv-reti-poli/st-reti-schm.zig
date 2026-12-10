// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Move log DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// movz = one row per file tried live (stat movd | fail + note); runz = one row per live run
pub const STEP = [_][:0]const u8{
\\CREATE TABLE movz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, rule TEXT NOT NULL, stat TEXT NOT NULL, from_path TEXT NOT NULL, toto_path TEXT NOT NULL, size INTEGER NOT NULL, time_modi INTEGER NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX movz_rule ON movz(rule);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, rulz INTEGER NOT NULL, movd INTEGER NOT NULL, fail INTEGER NOT NULL, byte INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW movz_fina AS SELECT rowi, rule, stat, from_path, toto_path, size, time_modi, note, time_made FROM movz ORDER BY rowi DESC;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
