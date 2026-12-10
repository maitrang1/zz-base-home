// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Row shapes and CSV/JSONL readers for the four file kinds: asks, consents, assets, receipts
// Flo: one Liner per kind; required columns checked at the header
// I/O: none (pure)
// Run: zig build test -Dfile=ru-ugcc-line.zig
// ===================================================================
const lpar = @import("ru-line-pars.zig");
pub const Aow = struct { cont: []const u8 = "", chan: []const u8 = "", kind: []const u8 = "", camp: []const u8 = "", note: []const u8 = "" };
pub const Cow = struct { rcod: []const u8 = "", scop: []const u8 = "", proof: []const u8 = "", expr: []const u8 = "" };
pub const Vow = struct { rcod: []const u8 = "", path: []const u8 = "", hash: []const u8 = "", size: []const u8 = "" };
pub const Rw = struct { rcod: []const u8 = "", phas: []const u8 = "", kind: []const u8 = "", refz: []const u8 = "", remo: []const u8 = "", time: []const u8 = "" };
pub const AL = lpar.Liner(Aow, &.{ "cont", "chan", "kind", "camp" });
pub const CL = lpar.Liner(Cow, &.{ "rcod", "scop", "proof" });
pub const VL = lpar.Liner(Vow, &.{ "rcod", "path", "hash" });
pub const RL = lpar.Liner(Rw, &.{ "rcod", "phas", "kind", "refz" });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
