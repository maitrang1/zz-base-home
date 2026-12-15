// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (pm-prod-mast-<niche>.db), one migration step per entry: 1 = products, sightings (posts), price history, status history, photos, price bands, events (the outbox), meta; 2 = each product's pt-prod-temp sheet link + market price; 3 = hist_note (every market-price check of a product, append-only) + view hist_fina (the newest per product); 4 = public price, trim, engine; 5 = photo URL; 6 = each product's odometer in km and in miles + its condition; 7 = each product's city (from loca-list.json); 8 = cove (one cover photo per product: its hash, Zalo URL, the photo set it was picked from, why, pinned by hand or AI-picked; hash '' = the AI gave no usable pick)
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr); append a STEP, never edit one
// I/O: none (consts) > used by st-prod-sqli.zig
// ===================================================================
// prod: one row per product; spec_iden/spec_fall/spec_sorc = its pt-prod-temp sheet link (fall = another trim), pric_mark = the newest good (conf high|mid) AI market price from hist_note, 0 = none yet; pric_publ = the price we show buyers; trim/engn = read from the posts, '' = unproven; pric.kind = ask (prod.pric) or publ (prod.pric_publ); hist_note: one row per check (conf high|mid|low|fail; low and fail never set pric_mark; pric_aske/atkm/year/pric_band = our own numbers at that time); stat draf|redy|live|sold|gone|hide|mrgd; into_priv = the product it joined (mrgd only) · sigh: one row per post (dd listing); sold = dd's group sold flag as last seen · pric/stat/evnt: append-only, rowi order = time order
pub const STEP = [_][:0]const u8{
\\CREATE TABLE prod(prod_priv TEXT NOT NULL PRIMARY KEY, prod_publ TEXT NOT NULL UNIQUE, stat TEXT NOT NULL, into_priv TEXT NOT NULL, bran TEXT NOT NULL, modl TEXT NOT NULL, year INTEGER NOT NULL, kmzz INTEGER NOT NULL, pric INTEGER NOT NULL, pric_typo INTEGER NOT NULL, text TEXT NOT NULL, acct TEXT NOT NULL, from_iden TEXT NOT NULL, from_name TEXT NOT NULL, time_frst INTEGER NOT NULL, time_last INTEGER NOT NULL, time_stat INTEGER NOT NULL, time_made INTEGER NOT NULL, time_updt INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX prod_stat ON prod(stat, time_last);
\\CREATE TABLE sigh(bund_iden TEXT NOT NULL PRIMARY KEY, prod_priv TEXT NOT NULL, clus_iden TEXT NOT NULL, acct TEXT NOT NULL, thre_iden TEXT NOT NULL, from_iden TEXT NOT NULL, from_name TEXT NOT NULL, time_frst INTEGER NOT NULL, time_last INTEGER NOT NULL, text TEXT NOT NULL, fild TEXT NOT NULL, bran TEXT NOT NULL, modl TEXT NOT NULL, year INTEGER NOT NULL, kmzz INTEGER NOT NULL, pric INTEGER NOT NULL, typo INTEGER NOT NULL, sold INTEGER NOT NULL, here INTEGER NOT NULL, time_made INTEGER NOT NULL, time_updt INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX sigh_prod ON sigh(prod_priv, time_frst);
\\CREATE TABLE pric(rowi INTEGER PRIMARY KEY AUTOINCREMENT, prod_priv TEXT NOT NULL, pric INTEGER NOT NULL, bund_iden TEXT NOT NULL, time_sent INTEGER NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX pric_prod ON pric(prod_priv);
\\CREATE TABLE stat(rowi INTEGER PRIMARY KEY AUTOINCREMENT, prod_priv TEXT NOT NULL, stat_from TEXT NOT NULL, stat_toto TEXT NOT NULL, whyz TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX stat_prod ON stat(prod_priv);
\\CREATE TABLE medi(prod_priv TEXT NOT NULL, hash TEXT NOT NULL, file TEXT NOT NULL, byte INTEGER NOT NULL, bund_iden TEXT NOT NULL, time_sent INTEGER NOT NULL, time_made INTEGER NOT NULL, PRIMARY KEY(prod_priv, hash)) WITHOUT ROWID;
\\CREATE TABLE band(bran TEXT NOT NULL, modl TEXT NOT NULL, year INTEGER NOT NULL, cntz INTEGER NOT NULL, pric_medi INTEGER NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(bran, modl, year)) WITHOUT ROWID;
\\CREATE TABLE evnt(rowi INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, prod_priv TEXT NOT NULL, prod_publ TEXT NOT NULL, valu TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE INDEX evnt_prod ON evnt(prod_priv);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW prod_fina AS SELECT p.*, (SELECT COUNT(*) FROM sigh s WHERE s.prod_priv = p.prod_priv) AS sigh_cntz, (SELECT COUNT(*) FROM medi m WHERE m.prod_priv = p.prod_priv) AS medi_cntz, (SELECT COUNT(*) FROM pric r WHERE r.prod_priv = p.prod_priv) AS pric_cntz FROM prod p WHERE p.stat <> 'mrgd';
,
\\ALTER TABLE prod ADD COLUMN spec_iden TEXT NOT NULL DEFAULT ''; ALTER TABLE prod ADD COLUMN spec_fall INTEGER NOT NULL DEFAULT 0; ALTER TABLE prod ADD COLUMN spec_sorc TEXT NOT NULL DEFAULT ''; ALTER TABLE prod ADD COLUMN pric_mark INTEGER NOT NULL DEFAULT 0;
,
\\CREATE TABLE hist_note(rowi INTEGER PRIMARY KEY AUTOINCREMENT, prod_priv TEXT NOT NULL, time_chek INTEGER NOT NULL, conf TEXT NOT NULL, pric_mark INTEGER NOT NULL, pric_lowz INTEGER NOT NULL, pric_high INTEGER NOT NULL, samp_coun INTEGER NOT NULL, sour_list TEXT NOT NULL, pric_aske INTEGER NOT NULL, atkm INTEGER NOT NULL, year INTEGER NOT NULL, pric_band INTEGER NOT NULL, chai_used TEXT NOT NULL, cost_micr INTEGER NOT NULL, whyz TEXT NOT NULL); CREATE INDEX hist_prod ON hist_note(prod_priv, rowi);
\\CREATE VIEW hist_fina AS SELECT h.* FROM hist_note h WHERE h.rowi = (SELECT MAX(x.rowi) FROM hist_note x WHERE x.prod_priv = h.prod_priv);
,
\\ALTER TABLE prod ADD COLUMN pric_publ INTEGER NOT NULL DEFAULT 0; ALTER TABLE prod ADD COLUMN trim TEXT NOT NULL DEFAULT ''; ALTER TABLE prod ADD COLUMN engn TEXT NOT NULL DEFAULT ''; ALTER TABLE pric ADD COLUMN kind TEXT NOT NULL DEFAULT 'ask';
,
\\ALTER TABLE medi ADD COLUMN urlz TEXT NOT NULL DEFAULT '';
,
\\ALTER TABLE prod ADD COLUMN odom_kmet INTEGER NOT NULL DEFAULT 0; ALTER TABLE prod ADD COLUMN odom_mile INTEGER NOT NULL DEFAULT 0; ALTER TABLE prod ADD COLUMN cond_name TEXT NOT NULL DEFAULT '';
,
\\ALTER TABLE prod ADD COLUMN loca_name TEXT NOT NULL DEFAULT '';
,
\\CREATE TABLE cove(prod_priv TEXT NOT NULL PRIMARY KEY, hash TEXT NOT NULL, urlz TEXT NOT NULL, setz TEXT NOT NULL, whyz TEXT NOT NULL, pinz INTEGER NOT NULL, chai_used TEXT NOT NULL, cost_micr INTEGER NOT NULL, time_made INTEGER NOT NULL) WITHOUT ROWID;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
