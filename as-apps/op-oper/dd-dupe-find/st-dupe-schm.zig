// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (dd-dupe-find-<niche>.db), one migration step per entry: listings + keys, photos + dHash, fetch log, pairs, groups, sold matches, meta, view clus_fina (the outbox for pm-prod-mast)
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr); append a STEP, never edit one
// I/O: none (consts) > used by st-dupe-sqli.zig
// ===================================================================
pub const STEP = [_][:0]const u8{
\\CREATE TABLE bund(bund_iden TEXT NOT NULL PRIMARY KEY, acct TEXT NOT NULL, from_iden TEXT NOT NULL, time_frst INTEGER NOT NULL, repo_bund TEXT NOT NULL, bran TEXT NOT NULL, modl TEXT NOT NULL, year INTEGER NOT NULL, plat TEXT NOT NULL, vinz TEXT NOT NULL, kmzz INTEGER NOT NULL, pric INTEGER NOT NULL, here INTEGER NOT NULL) WITHOUT ROWID;
\\CREATE TABLE phot(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, seqn INTEGER NOT NULL, bund_iden TEXT NOT NULL, time_sent INTEGER NOT NULL, urlz TEXT NOT NULL, shaz TEXT NOT NULL, want INTEGER NOT NULL, stat TEXT NOT NULL, dhas INTEGER NOT NULL, flat INTEGER NOT NULL, tryz INTEGER NOT NULL, time_next INTEGER NOT NULL, code_last TEXT NOT NULL, time_done INTEGER NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden, seqn)) WITHOUT ROWID; CREATE INDEX phot_bund ON phot(bund_iden); CREATE INDEX phot_pick ON phot(want, stat, time_next); CREATE INDEX phot_urlz ON phot(urlz);
\\CREATE TABLE fetc(rowi INTEGER PRIMARY KEY, time INTEGER NOT NULL, code INTEGER NOT NULL, word TEXT NOT NULL, byte INTEGER NOT NULL, mill INTEGER NOT NULL); CREATE INDEX fetc_time ON fetc(time);
\\CREATE TABLE pair(bund_one TEXT NOT NULL, bund_two TEXT NOT NULL, scor INTEGER NOT NULL, labl TEXT NOT NULL, whyz TEXT NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(bund_one, bund_two)) WITHOUT ROWID; CREATE INDEX pair_two ON pair(bund_two);
\\CREATE TABLE clus(bund_iden TEXT NOT NULL PRIMARY KEY, clus_iden TEXT NOT NULL, clus_size INTEGER NOT NULL, pric_lowe INTEGER NOT NULL, sold INTEGER NOT NULL, typo INTEGER NOT NULL, time_updt INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX clus_clus ON clus(clus_iden);
\\CREATE TABLE sold(evnt_iden TEXT NOT NULL PRIMARY KEY, bund_iden TEXT NOT NULL, scor INTEGER NOT NULL, whyz TEXT NOT NULL, time_sent INTEGER NOT NULL, time_updt INTEGER NOT NULL) WITHOUT ROWID;
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW clus_fina AS SELECT c.bund_iden, c.clus_iden, c.clus_size, c.pric_lowe, c.sold, c.typo, b.bran, b.modl, b.year, b.kmzz, b.pric, b.here, b.time_frst FROM clus c JOIN bund b ON b.bund_iden = c.bund_iden;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
