// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (pq-prod-queu-<niche>.db), one migration step per entry: 1 = one queue item per product + channel, events (every status change), meta, the old outbox view; 2 = no slots or asks, outbox = ready items; 3 = check and label the ready items again (new label wording); 4 = the source column dropped
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr); append a STEP, never edit one
// I/O: none (consts) > used by st-queu-sqli.zig
// ===================================================================
// item: stat new|bloc|redy|sent|fail|drop; whyz = why blocked or failed; fina = the labeled text (the exact post text); ap_iden and slot are unused since step 2 · evnt: append-only, rowi order = time order · view redy_fina = ready posts, first queued first (the outbox for the poster)
pub const STEP = [_][:0]const u8{
\\CREATE TABLE item(prod_priv TEXT NOT NULL, chan TEXT NOT NULL, prod_publ TEXT NOT NULL, vers INTEGER NOT NULL, sorc TEXT NOT NULL, stat TEXT NOT NULL, whyz TEXT NOT NULL, titl TEXT NOT NULL, capt TEXT NOT NULL, scri TEXT NOT NULL, fina TEXT NOT NULL, ap_iden TEXT NOT NULL, slot INTEGER NOT NULL, time_made INTEGER NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(prod_priv, chan)) WITHOUT ROWID; CREATE INDEX item_stat ON item(stat, chan, slot);
\\CREATE TABLE evnt(rowi INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, prod_priv TEXT NOT NULL, prod_publ TEXT NOT NULL, chan TEXT NOT NULL, vers INTEGER NOT NULL, whyz TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX evnt_prod ON evnt(prod_priv);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW slot_fina AS SELECT prod_priv, prod_publ, chan, vers, titl, fina, scri, ap_iden, slot FROM item WHERE stat = 'slot' ORDER BY slot;
,
\\UPDATE item SET stat = CASE stat WHEN 'expd' THEN 'new' ELSE 'redy' END, whyz = '', slot = 0, ap_iden = '' WHERE stat IN ('slot', 'askd', 'expd'); DROP VIEW slot_fina; CREATE VIEW redy_fina AS SELECT prod_priv, prod_publ, chan, vers, titl, fina, time_made FROM item WHERE stat = 'redy' ORDER BY time_made, prod_priv, chan;
,
\\UPDATE item SET stat = 'new' WHERE stat = 'redy';
,
// step 4: the AI label branch is gone (de-desc-gene dropped its AI): the source column goes too
\\ALTER TABLE item DROP COLUMN sorc;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
