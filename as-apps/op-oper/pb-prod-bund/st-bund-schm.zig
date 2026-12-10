// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (pb-prod-bund-<niche>.db), one migration step per entry: message mirror, bundles, members, fields, sold events, orphans, meta, view bund_fina
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr)
// I/O: none (consts) > used by st-bund-sqli.zig
// ===================================================================
pub const STEP = [_][:0]const u8{
\\CREATE TABLE mess(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, from_iden TEXT NOT NULL, from_name TEXT NOT NULL, time_sent INTEGER NOT NULL, kind TEXT NOT NULL, rowi INTEGER NOT NULL, recl INTEGER NOT NULL, plac INTEGER NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden)) WITHOUT ROWID; CREATE INDEX mess_free ON mess(plac, acct, thre_iden, from_iden, time_sent);
\\CREATE TABLE bund(bund_iden TEXT NOT NULL PRIMARY KEY, anch_iden TEXT NOT NULL, acct TEXT NOT NULL, thre_iden TEXT NOT NULL, from_iden TEXT NOT NULL, from_name TEXT NOT NULL, time_frst INTEGER NOT NULL, time_last INTEGER NOT NULL, text_join TEXT NOT NULL, text_hash TEXT NOT NULL, repo_bund TEXT, stat TEXT NOT NULL, warn TEXT NOT NULL) WITHOUT ROWID; CREATE INDEX bund_sell ON bund(acct, from_iden, text_hash); CREATE INDEX bund_keyz ON bund(acct, thre_iden, from_iden, time_last);
\\CREATE TABLE bund_mess(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, bund_iden TEXT NOT NULL, kind TEXT NOT NULL, side TEXT NOT NULL, whyz TEXT NOT NULL, time_sent INTEGER NOT NULL, rowi INTEGER NOT NULL, recl INTEGER NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden)) WITHOUT ROWID; CREATE INDEX bund_memb ON bund_mess(bund_iden);
\\CREATE TABLE bund_fild(bund_iden TEXT NOT NULL, fild TEXT NOT NULL, valu TEXT, mess_iden TEXT NOT NULL, PRIMARY KEY(bund_iden, fild)) WITHOUT ROWID;
\\CREATE TABLE evnt(evnt_iden TEXT NOT NULL PRIMARY KEY, kind TEXT NOT NULL, acct TEXT NOT NULL, thre_iden TEXT NOT NULL, from_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, time_sent INTEGER NOT NULL, text TEXT NOT NULL) WITHOUT ROWID; CREATE UNIQUE INDEX evnt_mess ON evnt(acct, thre_iden, mess_iden);
\\CREATE TABLE orph(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, kind TEXT NOT NULL, time_sent INTEGER NOT NULL, whyz TEXT NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden)) WITHOUT ROWID;
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW bund_fina AS SELECT b.*, (SELECT COUNT(*) FROM bund_mess m WHERE m.bund_iden = b.bund_iden AND m.kind <> 'medi') AS mess_cntz, (SELECT COUNT(*) FROM bund_mess m WHERE m.bund_iden = b.bund_iden AND m.kind = 'medi') AS medi_cntz, (SELECT COUNT(*) FROM bund r WHERE r.repo_bund = b.bund_iden) AS repo_cntz FROM bund b;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
