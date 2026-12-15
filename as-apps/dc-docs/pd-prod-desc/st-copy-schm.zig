// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (pd-prod-desc-<niche>.db), one migration step per entry: 1 = copy, versions, events (outbox), meta · 2 = channel ids renamed · 3 = old AI columns dropped · 4 = saved AI and edit rows, car form facts
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr); append a STEP, never edit one
// I/O: none (consts) > used by st-copy-sqli.zig
// ===================================================================
// copy: one row per product + channel; stat curr|drop (drop = the product left stat_list, row kept); vers +1 on each text change; hash = input fingerprint · hist: every version ever written · evnt: append-only, rowi order = time order · view copy_fina = current copy (the outbox for lw-clai-chec)
pub const STEP = [_][:0]const u8{
\\CREATE TABLE copy(prod_priv TEXT NOT NULL, chan TEXT NOT NULL, prod_publ TEXT NOT NULL, stat TEXT NOT NULL, vers INTEGER NOT NULL, hash TEXT NOT NULL, sorc TEXT NOT NULL, tool TEXT NOT NULL, ai_tryz INTEGER NOT NULL, ai_whyz TEXT NOT NULL, titl TEXT NOT NULL, capt TEXT NOT NULL, scri TEXT NOT NULL, time_made INTEGER NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(prod_priv, chan)) WITHOUT ROWID; CREATE INDEX copy_stat ON copy(stat, chan);
\\CREATE TABLE hist(rowi INTEGER PRIMARY KEY AUTOINCREMENT, prod_priv TEXT NOT NULL, chan TEXT NOT NULL, vers INTEGER NOT NULL, sorc TEXT NOT NULL, titl TEXT NOT NULL, capt TEXT NOT NULL, scri TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX hist_prod ON hist(prod_priv, chan);
\\CREATE TABLE evnt(rowi INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, prod_priv TEXT NOT NULL, prod_publ TEXT NOT NULL, chan TEXT NOT NULL, vers INTEGER NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX evnt_prod ON evnt(prod_priv);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW copy_fina AS SELECT prod_priv, prod_publ, chan, vers, sorc, titl, capt, scri, time_updt FROM copy WHERE stat = 'curr';
,
// step 2: channel ids renamed: shor (the Shorts video copy) > long, fbmp (Marketplace, now every small post) > shor; via a temporary id so the primary key never clashes
\\UPDATE copy SET chan = 'zzzz' WHERE chan = 'shor'; UPDATE copy SET chan = 'shor' WHERE chan = 'fbmp'; UPDATE copy SET chan = 'long' WHERE chan = 'zzzz'; UPDATE hist SET chan = 'zzzz' WHERE chan = 'shor'; UPDATE hist SET chan = 'shor' WHERE chan = 'fbmp'; UPDATE hist SET chan = 'long' WHERE chan = 'zzzz'; UPDATE evnt SET chan = 'zzzz' WHERE chan = 'shor'; UPDATE evnt SET chan = 'shor' WHERE chan = 'fbmp'; UPDATE evnt SET chan = 'long' WHERE chan = 'zzzz';
,
// step 3: the AI feature is gone: AI history lines and the AI day count removed, the AI columns (sorc, tool, ai_tryz, ai_whyz) dropped, the view made again without sorc
\\DROP VIEW copy_fina; DELETE FROM hist WHERE sorc = 'ai'; DELETE FROM metz WHERE keyz = 'ai_day'; ALTER TABLE hist DROP COLUMN sorc; ALTER TABLE copy DROP COLUMN sorc; ALTER TABLE copy DROP COLUMN tool; ALTER TABLE copy DROP COLUMN ai_tryz; ALTER TABLE copy DROP COLUMN ai_whyz; CREATE VIEW copy_fina AS SELECT prod_priv, prod_publ, chan, vers, titl, capt, scri, time_updt FROM copy WHERE stat = 'curr';
,
// step 4: AI and hand-edit rows (kind ai|edit) and the car form facts prod-data exports
\\CREATE TABLE aire(prod_priv TEXT NOT NULL, chan TEXT NOT NULL, kind TEXT NOT NULL, inkey TEXT NOT NULL, base TEXT NOT NULL, titl TEXT NOT NULL, capt TEXT NOT NULL, time_made INTEGER NOT NULL, PRIMARY KEY(prod_priv, chan, kind)) WITHOUT ROWID; CREATE TABLE form(prod_priv TEXT NOT NULL PRIMARY KEY, prod_publ TEXT NOT NULL, bran TEXT NOT NULL, modl TEXT NOT NULL, gear TEXT NOT NULL, fuel TEXT NOT NULL, body TEXT NOT NULL, time_updt INTEGER NOT NULL) WITHOUT ROWID;
,
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
