// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared order and history row types
// Flo: plain structs, no logic
// I/O: none (types only)
// ===================================================================
pub const Ordr = struct { keyz: i64 = 0, refz: []const u8 = "", plat: []const u8 = "", hand: []const u8 = "", sku: []const u8 = "", rond: []const u8 = "", qtyz: i64 = 1, costz: i64 = 0, name: []const u8 = "", phon: []const u8 = "", addr: []const u8 = "", carr: []const u8 = "", trak: []const u8 = "", note: []const u8 = "", stat: []const u8 = "new", cret: i64 = 0, updt: i64 = 0 };
pub const Hrow = struct { seqz: i64, fromz: []const u8, toz: []const u8, whyz: []const u8, timz: i64 };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
