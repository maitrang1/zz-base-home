// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: SEO DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// seoz = one row per picked product (rewritten when picked again; seoz_hist keeps the old ones): the title, description, tags and chapters as JSON lists, ready for the publisher; runz = one row per live run; view seoz_fina = the publisher's inbox, newest first
pub const STEP = [_][:0]const u8{
\\CREATE TABLE seoz(prod_priv TEXT NOT NULL PRIMARY KEY, prod_publ TEXT NOT NULL, titl TEXT NOT NULL, desc TEXT NOT NULL, tags TEXT NOT NULL, chap TEXT NOT NULL, time_made INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX seoz_made ON seoz(time_made);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, picks INTEGER NOT NULL, todo INTEGER NOT NULL, made INTEGER NOT NULL, skip INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW seoz_fina AS SELECT prod_priv, prod_publ, titl, desc, tags, chap, time_made FROM seoz ORDER BY time_made DESC, prod_priv;
,
\\CREATE TABLE seoz_hist(prod_priv TEXT NOT NULL, prod_publ TEXT NOT NULL, titl TEXT NOT NULL, desc TEXT NOT NULL, tags TEXT NOT NULL, chap TEXT NOT NULL, time_made INTEGER NOT NULL);
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
