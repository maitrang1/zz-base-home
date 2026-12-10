// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared product, receipt and total row types
// Flo: plain structs, no logic
// I/O: none (types only)
// ===================================================================
pub const Item = struct { keyz: i64 = 0, skuz: []const u8 = "", shop: []const u8 = "", titl: []const u8 = "", pric: i64 = 0, stoc: i64 = 0, note: []const u8 = "", stat: []const u8 = "live", vers: i64 = 1, sync: i64 = 0, cret: i64 = 0, updt: i64 = 0 };
pub const Rcpt = struct { seqz: i64 = 0, item: i64 = 0, refz: []const u8 = "", kind: []const u8 = "", vers: i64 = 0, remo: []const u8 = "", timz: i64 = 0 };
pub const Tots = struct { okay: i64 = 0, fail: i64 = 0 };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
