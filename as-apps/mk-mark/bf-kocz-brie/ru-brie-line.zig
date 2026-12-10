// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shape of the briefs owner file (one row = one creator and campaign)
// Flo: plain struct of text + one Liner (required columns named)
// I/O: none (types and reader only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Bow = struct { plat: []const u8 = "", hand: []const u8 = "", camp: []const u8 = "", kind: []const u8 = "", star: []const u8 = "", endd: []const u8 = "", fee: []const u8 = "", dlvr: []const u8 = "", post: []const u8 = "", tmpl: []const u8 = "", note: []const u8 = "" };
pub const BL = lpar.Liner(Bow, &.{ "plat", "hand", "camp" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
