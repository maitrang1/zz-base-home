// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (mb-medi-bund-<niche>.db), one migration step per entry: bundle mirror, media items, fetch log, meta, views bund_medi + bund_fina + file_list
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr); consecutive \\ lines are ONE string, so a new step starts after a line holding only a comma
// I/O: none (consts) > used by st-medi-sqli.zig
// ===================================================================
// bund: pb's bundles; medi_bund = the bundle whose media this one shows (itself, or repo_bund for a repost with no media); list = 1 only for a captioned live bundle; here = 0 once pb no longer has it
// medi: one row per media item (key = the item); memb = 0 once pb no longer lists it; stat new|done|fail|gone; file = path under the data folder; fetc: one row per network call (append-only)
pub const STEP = [_][:0]const u8{
\\CREATE TABLE bund(bund_iden TEXT NOT NULL PRIMARY KEY, acct TEXT NOT NULL, thre_iden TEXT NOT NULL, from_iden TEXT NOT NULL, time_frst INTEGER NOT NULL, time_last INTEGER NOT NULL, stat TEXT NOT NULL, repo_bund TEXT, medi_bund TEXT NOT NULL, list INTEGER NOT NULL, here INTEGER NOT NULL) WITHOUT ROWID; CREATE INDEX bund_medi_bund ON bund(medi_bund);
\\CREATE TABLE medi(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, seqn INTEGER NOT NULL, bund_iden TEXT NOT NULL, kind TEXT NOT NULL, time_sent INTEGER NOT NULL, urlz TEXT NOT NULL, name TEXT NOT NULL, memb INTEGER NOT NULL, recl INTEGER NOT NULL, stat TEXT NOT NULL, tryz INTEGER NOT NULL, time_next INTEGER NOT NULL, code_last TEXT NOT NULL, file TEXT NOT NULL, hash TEXT NOT NULL, byte INTEGER NOT NULL, mime TEXT NOT NULL, time_done INTEGER NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden, seqn)) WITHOUT ROWID; CREATE INDEX medi_bund ON medi(bund_iden); CREATE INDEX medi_pick ON medi(stat, time_sent); CREATE INDEX medi_urlz ON medi(urlz); CREATE INDEX medi_hash ON medi(hash);
\\CREATE TABLE fetc(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_frst INTEGER NOT NULL, acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, seqn INTEGER NOT NULL, code INTEGER NOT NULL, word TEXT NOT NULL, byte INTEGER NOT NULL, mill INTEGER NOT NULL); CREATE INDEX fetc_time ON fetc(time_frst);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW bund_medi AS SELECT b.bund_iden AS bund_iden, m.bund_iden AS ownr_bund, m.acct, m.thre_iden, m.mess_iden, m.seqn, m.kind, m.time_sent, m.urlz, m.stat, m.file, m.hash, m.byte, m.mime FROM bund b JOIN medi m ON m.bund_iden = b.medi_bund WHERE m.memb = 1 AND m.recl = 0;
\\CREATE VIEW bund_fina AS SELECT b.*, (SELECT COUNT(*) FROM bund_medi x WHERE x.bund_iden = b.bund_iden) AS medi_cntz, (SELECT COUNT(*) FROM bund_medi x WHERE x.bund_iden = b.bund_iden AND x.stat = 'done') AS done_cntz FROM bund b;
\\CREATE VIEW file_list AS SELECT hash, MIN(file) AS file, MAX(byte) AS byte, MIN(mime) AS mime, COUNT(*) AS used_cntz FROM medi WHERE stat = 'done' GROUP BY hash;
,
// step 2: time_dele = when dele moved the file to the trash (0 = still here); file_list then lists only files on disk
\\ALTER TABLE medi ADD COLUMN time_dele INTEGER NOT NULL DEFAULT 0; DROP VIEW file_list; CREATE VIEW file_list AS SELECT hash, MIN(file) AS file, MAX(byte) AS byte, MIN(mime) AS mime, COUNT(*) AS used_cntz FROM medi WHERE stat = 'done' AND time_dele = 0 GROUP BY hash;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
