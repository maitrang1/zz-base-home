// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Row shapes for the order file and the tracking file
// Flo: name every column once; Liner gives the parsers
// I/O: none (types) > Orw and Trw with their line readers
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Orw = struct { refz: []const u8 = "", plat: []const u8 = "", hand: []const u8 = "", sku: []const u8 = "", rond: []const u8 = "", qtyz: []const u8 = "", costz: []const u8 = "", name: []const u8 = "", phon: []const u8 = "", addr: []const u8 = "", carr: []const u8 = "", trak: []const u8 = "", note: []const u8 = "" };
pub const Trw = struct { ordr: []const u8 = "", refz: []const u8 = "", stat: []const u8 = "", carr: []const u8 = "", trak: []const u8 = "", note: []const u8 = "", time: []const u8 = "" };
pub const OL = lpar.Liner(Orw, &.{ "plat", "hand", "sku" });
pub const TL = lpar.Liner(Trw, &.{"stat"});
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
