// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shape of the creator numbers owner file (one row = one creator)
// Flo: plain struct of text + one Liner (required columns named)
// I/O: none (types and reader only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Fow = struct { plat: []const u8 = "", hand: []const u8 = "", foll: []const u8 = "", folg: []const u8 = "", post: []const u8 = "", acct: []const u8 = "", like: []const u8 = "", comm: []const u8 = "", uniq: []const u8 = "", spam: []const u8 = "", grow: []const u8 = "", bio: []const u8 = "", pic: []const u8 = "", note: []const u8 = "" };
pub const ML = lpar.Liner(Fow, &.{ "plat", "hand" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
