// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (qp-post-queu-<niche>.db), one migration step per entry: 1 = one queue item per product + channel, events (every status change), meta, the poster outbox view
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr); append a STEP, never edit one
// I/O: none (consts) > used by st-queu-sqli.zig
// ===================================================================
// item: stat new|bloc|askd|redy|slot|sent|fail|expd|drop; whyz = why blocked or failed; fina = the labeled text sent to ap-queu-gate (the exact post text); ap_iden = the ask id; slot = UTC ms of the planned post (0 = none) · evnt: append-only, rowi order = time order · view slot_fina = planned posts in time order (the outbox for the poster)
pub const STEP = [_][:0]const u8{
\\CREATE TABLE item(prod_priv TEXT NOT NULL, chan TEXT NOT NULL, prod_publ TEXT NOT NULL, vers INTEGER NOT NULL, sorc TEXT NOT NULL, stat TEXT NOT NULL, whyz TEXT NOT NULL, titl TEXT NOT NULL, capt TEXT NOT NULL, scri TEXT NOT NULL, fina TEXT NOT NULL, ap_iden TEXT NOT NULL, slot INTEGER NOT NULL, time_made INTEGER NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(prod_priv, chan)) WITHOUT ROWID; CREATE INDEX item_stat ON item(stat, chan, slot);
\\CREATE TABLE evnt(rowi INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, prod_priv TEXT NOT NULL, prod_publ TEXT NOT NULL, chan TEXT NOT NULL, vers INTEGER NOT NULL, whyz TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX evnt_prod ON evnt(prod_priv);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW slot_fina AS SELECT prod_priv, prod_publ, chan, vers, titl, fina, scri, ap_iden, slot FROM item WHERE stat = 'slot' ORDER BY slot;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
