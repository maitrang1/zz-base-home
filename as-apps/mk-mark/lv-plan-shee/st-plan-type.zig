// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared session, pin, receipt and total row types
// Flo: plain structs, no logic
// I/O: none (types only)
// Run: zig build test -Dfile=st-plan-type.zig
// ===================================================================
pub const Sess = struct { keyz: i64 = 0, scod: []const u8 = "", host: []const u8 = "", chan: []const u8 = "", titl: []const u8 = "", star: i64 = 0, endz: i64 = 0, note: []const u8 = "", stat: []const u8 = "plan", strt: i64 = 0, stpd: i64 = 0, cret: i64 = 0, updt: i64 = 0 };
pub const Pin = struct { sess: i64 = 0, ordz: i64 = 0, skuz: []const u8 = "", offs: i64 = 0, scrp: []const u8 = "" };
pub const Rcpt = struct { seqz: i64 = 0, sess: i64 = 0, refz: []const u8 = "", phas: []const u8 = "", kind: []const u8 = "", remo: []const u8 = "", timz: i64 = 0 };
pub const Tots = struct { star_okay: i64 = 0, star_fail: i64 = 0, stop_okay: i64 = 0, stop_fail: i64 = 0 };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
