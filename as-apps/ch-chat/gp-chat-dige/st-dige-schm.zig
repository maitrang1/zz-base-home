// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Digest DB schema, one STEP per version (append only, never edit a step)
// Flo: STEP[i] runs once when user_version = i
// I/O: SQL text > st-stor-sqli migr
// ===================================================================
// dige = one row per local day + chat (re-run = replace); topf, word, ques, ai_text = JSON; runz = one row per live run
pub const STEP = [_][:0]const u8{
\\CREATE TABLE dige(day TEXT NOT NULL, acct TEXT NOT NULL, thre TEXT NOT NULL, name TEXT NOT NULL, busy INTEGER NOT NULL, msgz INTEGER NOT NULL, text INTEGER NOT NULL, phot INTEGER NOT NULL, othr INTEGER NOT NULL, from_cnt INTEGER NOT NULL, hour INTEGER NOT NULL, hour_cnt INTEGER NOT NULL, topf TEXT NOT NULL, word TEXT NOT NULL, ques TEXT NOT NULL, ai_text TEXT NOT NULL, ai_whyz TEXT NOT NULL, time_made INTEGER NOT NULL, PRIMARY KEY(day, acct, thre)) WITHOUT ROWID;
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, day TEXT NOT NULL, time_made INTEGER NOT NULL, chat INTEGER NOT NULL, busy INTEGER NOT NULL, ai_okay INTEGER NOT NULL, ai_fail INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW dige_fina AS SELECT day, acct, thre, name, busy, msgz, text, phot, othr, from_cnt, hour, hour_cnt, topf, word, ques, ai_text, ai_whyz, time_made FROM dige ORDER BY day DESC, busy DESC, msgz DESC, name;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
