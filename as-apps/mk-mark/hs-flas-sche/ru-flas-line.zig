// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Raw line shapes for the two import files: deals (impo) and receipts (trak)
// Flo: plain structs of text + one Liner each (required columns named)
// I/O: none (types and readers only)
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Dow = struct { chan: []const u8 = "", skuz: []const u8 = "", bpri: []const u8 = "", dpri: []const u8 = "", star: []const u8 = "", endz: []const u8 = "", note: []const u8 = "" };
pub const Rw = struct { dcod: []const u8 = "", phas: []const u8 = "", kind: []const u8 = "", refz: []const u8 = "", remo: []const u8 = "", time: []const u8 = "" };
pub const DL = lpar.Liner(Dow, &.{ "chan", "skuz", "bpri", "dpri", "star", "endz" });
pub const RL = lpar.Liner(Rw, &.{ "dcod", "phas", "kind", "refz" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
