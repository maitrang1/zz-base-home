// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: View DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// cust = one row per person ever seen (replaced each live run; a row no longer in the sources keeps its old time_seen); runz = one row per live run; view cust_fina = the people of the last run
pub const STEP = [_][:0]const u8{
\\CREATE TABLE cust(iden TEXT NOT NULL PRIMARY KEY, kind TEXT NOT NULL, name TEXT NOT NULL, link TEXT NOT NULL, part_pubi TEXT NOT NULL, part_stat TEXT NOT NULL, phon_mask TEXT NOT NULL, zalo_acct TEXT NOT NULL, zalo_from TEXT NOT NULL, zalo_name TEXT NOT NULL, msgz INTEGER NOT NULL, text INTEGER NOT NULL, phot INTEGER NOT NULL, thre INTEGER NOT NULL, dmzz INTEGER NOT NULL, time_frst INTEGER NOT NULL, time_last INTEGER NOT NULL, orde INTEGER NOT NULL, time_seen INTEGER NOT NULL) WITHOUT ROWID;
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, both INTEGER NOT NULL, part INTEGER NOT NULL, zalo INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW cust_fina AS SELECT * FROM cust WHERE time_seen = (SELECT COALESCE(MAX(time_made), 0) FROM runz) ORDER BY CASE kind WHEN 'both' THEN 0 WHEN 'part' THEN 1 ELSE 2 END, msgz DESC, iden;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
