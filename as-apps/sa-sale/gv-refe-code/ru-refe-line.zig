// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shapes for the two import files: codes (impo) and usage (trak)
// Flo: plain structs of text + one Liner each (required columns named)
// I/O: none (types and readers only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Cow = struct { plat: []const u8 = "", hand: []const u8 = "", camp: []const u8 = "", codz: []const u8 = "", rfer: []const u8 = "", refe: []const u8 = "", note: []const u8 = "" };
pub const Uow = struct { codz: []const u8 = "", kind: []const u8 = "", refz: []const u8 = "", qtyz: []const u8 = "", amnt: []const u8 = "", time: []const u8 = "" };
pub const CL = lpar.Liner(Cow, &.{ "plat", "hand", "camp" });
pub const UL = lpar.Liner(Uow, &.{ "codz", "kind", "refz" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
