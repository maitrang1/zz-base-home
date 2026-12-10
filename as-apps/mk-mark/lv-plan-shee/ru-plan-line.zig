// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shapes for the two import files: sessions (impo) and receipts (trak)
// Flo: plain structs of text + one Liner each (required columns named)
// I/O: none (types and readers only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Sow = struct { chan: []const u8 = "", host: []const u8 = "", titl: []const u8 = "", star: []const u8 = "", endz: []const u8 = "", note: []const u8 = "" };
pub const Pw = struct { scod: []const u8 = "", ordz: []const u8 = "", skuz: []const u8 = "", offs: []const u8 = "", scrp: []const u8 = "" };
pub const Rw = struct { scod: []const u8 = "", phas: []const u8 = "", kind: []const u8 = "", refz: []const u8 = "", remo: []const u8 = "", time: []const u8 = "" };
pub const SL = lpar.Liner(Sow, &.{ "chan", "host", "titl", "star", "endz" });
pub const PL = lpar.Liner(Pw, &.{ "scod", "ordz", "skuz", "offs" });
pub const RL = lpar.Liner(Rw, &.{ "scod", "phas", "kind", "refz" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
