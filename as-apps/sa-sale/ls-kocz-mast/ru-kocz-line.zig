// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shapes for the two owner files: creators (impo) and deals (deal)
// Flo: plain structs of text + one Liner each (required columns named)
// I/O: none (types and readers only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Kow = struct { plat: []const u8 = "", hand: []const u8 = "", name: []const u8 = "", kind: []const u8 = "", tier: []const u8 = "", agen: []const u8 = "", tags: []const u8 = "", foll: []const u8 = "", link: []const u8 = "", stat: []const u8 = "", note: []const u8 = "" };
pub const Dow = struct { plat: []const u8 = "", hand: []const u8 = "", camp: []const u8 = "", kind: []const u8 = "", star: []const u8 = "", endd: []const u8 = "", fee: []const u8 = "", dlvr: []const u8 = "", stat: []const u8 = "", note: []const u8 = "" };
pub const KL = lpar.Liner(Kow, &.{ "plat", "hand" });
pub const DL = lpar.Liner(Dow, &.{ "plat", "hand", "camp" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
