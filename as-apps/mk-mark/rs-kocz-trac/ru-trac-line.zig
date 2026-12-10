// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shape of the metrics owner file (one row = one creator, campaign and day)
// Flo: plain struct of text + one Liner (required columns named)
// I/O: none (types and reader only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Mow = struct { plat: []const u8 = "", hand: []const u8 = "", camp: []const u8 = "", day: []const u8 = "", view: []const u8 = "", lead: []const u8 = "", ordr: []const u8 = "", cost: []const u8 = "", note: []const u8 = "" };
pub const ML = lpar.Liner(Mow, &.{ "plat", "hand", "camp", "day" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
