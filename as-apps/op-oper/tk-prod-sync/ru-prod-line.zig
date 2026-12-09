// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shapes for the two import files: products (impo) and receipts (trak)
// Flo: plain structs of text + one Liner each (required columns named)
// I/O: none (types and readers only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Iow = struct { shop: []const u8 = "", skuz: []const u8 = "", titl: []const u8 = "", pric: []const u8 = "", stoc: []const u8 = "", stat: []const u8 = "", note: []const u8 = "" };
pub const Rw = struct { skuz: []const u8 = "", kind: []const u8 = "", refz: []const u8 = "", vers: []const u8 = "", remo: []const u8 = "", time: []const u8 = "" };
pub const IL = lpar.Liner(Iow, &.{ "shop", "skuz", "titl", "pric", "stoc" });
pub const RL = lpar.Liner(Rw, &.{ "skuz", "kind", "refz" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
