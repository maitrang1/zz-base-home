// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared row types: creator, score result, score row
// Flo: plain structs, no logic; -1 means a number is unknown
// I/O: none (types only) > used by st-find-* and ru-*
// ===================================================================
pub const Cand = struct { plat: []const u8 = "", hand: []const u8 = "", name: []const u8 = "", foll: i64 = -1, post_samp: i64 = -1, view_aver: i64 = -1, like_aver: i64 = -1, comm_aver: i64 = -1, shar_aver: i64 = -1, save_aver: i64 = -1, bioz: []const u8 = "", tags: []const u8 = "", loca: []const u8 = "", lang: []const u8 = "", audi_regi_perc: i64 = -1, link: []const u8 = "", srcz: []const u8 = "", seen: i64 = 0, keyz: i64 = 0 };
pub const Sres = struct { tier: []const u8 = "", nich: i64 = 0, regi: i64 = 0, enga: i64 = 0, tota: i64 = 0, erat: i64 = -1, gate: []const u8 = "", whyz: []const u8 = "" };
pub const Srow = struct { cand: i64, brie: []const u8, res: Sres, stat: []const u8, updt: i64 };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
