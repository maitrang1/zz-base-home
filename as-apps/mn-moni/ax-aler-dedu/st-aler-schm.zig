// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Alert DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// incd = one row per incident (open until the thing is green or gone); aler = the messages (wait > redy, or skip); view aler_fina = the outbox for nf-push-send
pub const STEP = [_][:0]const u8{
\\CREATE TABLE incd(iden INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, name TEXT NOT NULL, stat TEXT NOT NULL, note TEXT NOT NULL, hits INTEGER NOT NULL, esca INTEGER NOT NULL, time_open INTEGER NOT NULL, time_last INTEGER NOT NULL, time_clos INTEGER NOT NULL); CREATE INDEX incd_name ON incd(kind, name, stat);
\\CREATE TABLE aler(rowi INTEGER PRIMARY KEY AUTOINCREMENT, incd INTEGER NOT NULL, kind TEXT NOT NULL, text TEXT NOT NULL, stat TEXT NOT NULL, time_made INTEGER NOT NULL, time_due INTEGER NOT NULL); CREATE INDEX aler_stat ON aler(stat, time_due);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW aler_fina AS SELECT rowi, incd, kind, text, time_due FROM aler WHERE stat = 'redy' ORDER BY rowi;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
