// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Conversion DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// conv = one row per photo (hash of the JPEG XL master) and preset: done with the JPEG size, or fail with the reason; runz = one row per live run; view conv_fina = newest first
pub const STEP = [_][:0]const u8{
\\CREATE TABLE conv(hash TEXT NOT NULL, chan TEXT NOT NULL, stat TEXT NOT NULL, wide INTEGER NOT NULL, high INTEGER NOT NULL, byte INTEGER NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL, PRIMARY KEY(hash, chan)) WITHOUT ROWID; CREATE INDEX conv_time ON conv(time_made);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, live INTEGER NOT NULL, seen INTEGER NOT NULL, todo INTEGER NOT NULL, made INTEGER NOT NULL, fail INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW conv_fina AS SELECT hash, chan, stat, wide, high, byte, note, time_made FROM conv ORDER BY time_made DESC, hash, chan;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
