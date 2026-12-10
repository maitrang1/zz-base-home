// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB schema (pt-prod-temp-<niche>.db), one migration step per entry: 1 = template rows + versions, items, values, meta; 2 = spec sheets (spec, spev), product links (spmp), misses (spms); 3 = spmp.here (a link no run needs is hidden, never deleted)
// Flo: STEP[i] runs once when user_version = i (st-stor-sqli migr); append a STEP, never edit one
// I/O: none (consts) > used by st-temp-sqli.zig
// ===================================================================
pub const STEP = [_][:0]const u8{
\\CREATE TABLE tmpl(name TEXT PRIMARY KEY, ordr INTEGER NOT NULL, grup TEXT NOT NULL, kind TEXT NOT NULL, allo TEXT NOT NULL, minz INTEGER NOT NULL, maxz INTEGER NOT NULL, lenz INTEGER NOT NULL, from_list TEXT NOT NULL, publ INTEGER NOT NULL, mean TEXT NOT NULL, oldk TEXT NOT NULL, oldv TEXT NOT NULL, vers INTEGER NOT NULL, here INTEGER NOT NULL) STRICT;
\\CREATE TABLE tmvz(vers INTEGER PRIMARY KEY, hash TEXT NOT NULL UNIQUE, rowz INTEGER NOT NULL, time INTEGER NOT NULL) STRICT;
\\CREATE TABLE item(item_iden TEXT PRIMARY KEY, sorc TEXT NOT NULL, oldc TEXT NOT NULL, file TEXT NOT NULL, file_shaz TEXT NOT NULL, fold TEXT NOT NULL, time_post TEXT NOT NULL, time_last TEXT NOT NULL, twin INTEGER NOT NULL, here INTEGER NOT NULL, time_updt INTEGER NOT NULL) STRICT;
\\CREATE TABLE valu(item_iden TEXT NOT NULL REFERENCES item(item_iden), name TEXT NOT NULL, valu TEXT NOT NULL, made TEXT NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(item_iden, name)) STRICT;
\\CREATE TABLE metz(keyz TEXT PRIMARY KEY, valu TEXT NOT NULL) STRICT;
,
\\CREATE TABLE spec(spec_iden TEXT PRIMARY KEY, bran TEXT NOT NULL, modl TEXT NOT NULL, trim TEXT NOT NULL, year INTEGER NOT NULL, sorc TEXT NOT NULL, here INTEGER NOT NULL, time_updt INTEGER NOT NULL) STRICT;
\\CREATE TABLE spev(spec_iden TEXT NOT NULL REFERENCES spec(spec_iden), name TEXT NOT NULL, valu TEXT NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(spec_iden, name)) STRICT;
\\CREATE TABLE spmp(part_iden TEXT NOT NULL, clus_iden TEXT NOT NULL, spec_iden TEXT NOT NULL REFERENCES spec(spec_iden), fall INTEGER NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(part_iden, clus_iden)) STRICT;
\\CREATE TABLE spms(spec_iden TEXT PRIMARY KEY, tryz INTEGER NOT NULL, whyz TEXT NOT NULL, time_last INTEGER NOT NULL, here INTEGER NOT NULL) STRICT;
\\CREATE INDEX spec_bmy ON spec(bran, modl, year);
,
\\ALTER TABLE spmp ADD COLUMN here INTEGER NOT NULL DEFAULT 1;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
