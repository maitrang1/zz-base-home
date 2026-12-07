// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shape for the mock order-events file (placeholder upstream, no order app built yet)
// Flo: plain struct of text + one Liner (required columns named)
// I/O: none (types and readers only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Ow = struct { ordz: []const u8 = "", codz: []const u8 = "", cust: []const u8 = "", amnt: []const u8 = "", time: []const u8 = "" };
pub const OL = lpar.Liner(Ow, &.{ "ordz", "codz", "cust" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
