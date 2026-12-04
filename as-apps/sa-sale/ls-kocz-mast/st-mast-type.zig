// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared creator, result, deal and history row types
// Flo: plain structs, no logic
// I/O: none (types only)
// ===================================================================
pub const Kocz = struct { keyz: i64 = 0, plat: []const u8 = "", hand: []const u8 = "", name: []const u8 = "", kind: []const u8 = "koc", tier: []const u8 = "", agen: []const u8 = "", tags: []const u8 = "", foll: i64 = 0, link: []const u8 = "", note: []const u8 = "", stat: []const u8 = "pros", cret: i64 = 0, updt: i64 = 0 };
pub const Rslt = struct { kocz: i64 = 0, scor: i64 = -1, brie: []const u8 = "", shor: i64 = 0, ship: i64 = 0, dlvd: i64 = 0, fail: i64 = 0, issu: i64 = 0, retr: i64 = 0, codz: []const u8 = "", last: i64 = 0 };
pub const Deal = struct { keyz: i64 = 0, kocz: i64 = 0, camp: []const u8 = "", kind: []const u8 = "once", star: i64 = 0, endd: i64 = 0, fee: i64 = 0, dlvr: i64 = 0, note: []const u8 = "", stat: []const u8 = "open", cret: i64 = 0, updt: i64 = 0 };
pub const Hist = struct { seqz: i64 = 0, kocz: i64 = 0, frmz: []const u8 = "", toz: []const u8 = "", whyz: []const u8 = "", note: []const u8 = "", timz: i64 = 0 };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
