// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// pick = one row per product ever picked (once per item): local day + slot hour, score + reason; runz = one row per live run; view pick_fina = the Shorts makers' inbox, newest first
pub const STEP = [_][:0]const u8{
\\CREATE TABLE pick(prod_priv TEXT NOT NULL PRIMARY KEY, prod_publ TEXT NOT NULL, name TEXT NOT NULL, dayz TEXT NOT NULL, slot INTEGER NOT NULL, scor INTEGER NOT NULL, whyz TEXT NOT NULL, time_made INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX pick_dayz ON pick(dayz, slot);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, live INTEGER NOT NULL, cand INTEGER NOT NULL, pick INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW pick_fina AS SELECT prod_priv, prod_publ, name, dayz, slot, scor, whyz, time_made FROM pick ORDER BY dayz DESC, slot DESC, scor DESC;
,
// app renamed 2026-12-12: move the stored profile of an older pick DB to the new name
\\UPDATE metz SET valu='pr-prod-rank' WHERE keyz='prof' AND valu='rf-prom-rank';
,
// a product can be picked again: one row per pick, with the price then and the model key; the old table stays as pick_old
\\DROP VIEW pick_fina; ALTER TABLE pick RENAME TO pick_old;
\\CREATE TABLE pick(rowi INTEGER PRIMARY KEY AUTOINCREMENT, prod_priv TEXT NOT NULL, prod_publ TEXT NOT NULL, name TEXT NOT NULL, dayz TEXT NOT NULL, slot INTEGER NOT NULL, scor INTEGER NOT NULL, whyz TEXT NOT NULL, time_made INTEGER NOT NULL, pric INTEGER NOT NULL DEFAULT 0, kind TEXT NOT NULL DEFAULT '');
\\INSERT INTO pick(prod_priv, prod_publ, name, dayz, slot, scor, whyz, time_made) SELECT prod_priv, prod_publ, name, dayz, slot, scor, whyz, time_made FROM pick_old ORDER BY time_made;
\\CREATE INDEX pick_slot ON pick(dayz, slot); CREATE INDEX pick_prod ON pick(prod_priv, time_made);
\\CREATE VIEW pick_fina AS SELECT prod_priv, prod_publ, name, dayz, slot, scor, whyz, time_made FROM pick ORDER BY dayz DESC, slot DESC, scor DESC;
,
// 0.4.0 rank only: one row per product, rank 0 = no longer ranked; the pick tables stay as history (pick_fina unchanged)
\\CREATE TABLE rank(prod_priv TEXT NOT NULL PRIMARY KEY, prod_publ TEXT NOT NULL, name TEXT NOT NULL, stat TEXT NOT NULL, rank INTEGER NOT NULL, scor INTEGER NOT NULL, whyz TEXT NOT NULL, time_made INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX rank_rank ON rank(rank);
\\CREATE VIEW rank_fina AS SELECT prod_priv, prod_publ, name, stat, rank, scor, whyz, time_made FROM rank WHERE rank>0 ORDER BY rank;
,
\\ALTER TABLE rank ADD COLUMN redy INTEGER NOT NULL DEFAULT 0; ALTER TABLE rank ADD COLUMN miss TEXT NOT NULL DEFAULT '';
\\DROP VIEW rank_fina; CREATE VIEW rank_fina AS SELECT prod_priv, prod_publ, name, stat, rank, scor, whyz, time_made, redy, miss FROM rank WHERE rank>0 ORDER BY rank;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
