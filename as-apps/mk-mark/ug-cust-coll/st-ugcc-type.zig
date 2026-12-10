// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared request, receipt and total row types
// Flo: plain structs, no logic
// I/O: none (types only)
// Run: zig build test -Dfile=st-ugcc-type.zig
// ===================================================================
pub const Req = struct { keyz: i64 = 0, rcod: []const u8 = "", cont: []const u8 = "", chan: []const u8 = "", akin: []const u8 = "", camp: []const u8 = "", note: []const u8 = "", stat: []const u8 = "ask", scop: []const u8 = "", proof: []const u8 = "", grnt: i64 = 0, expr: i64 = 0, path: []const u8 = "", hash: []const u8 = "", size: i64 = 0, apvd: i64 = 0, revd: i64 = 0, why: []const u8 = "", cret: i64 = 0, updt: i64 = 0 };
pub const Rcpt = struct { seqz: i64 = 0, req: i64 = 0, refz: []const u8 = "", phas: []const u8 = "", kind: []const u8 = "", remo: []const u8 = "", timz: i64 = 0 };
pub const Tots = struct { send_okay: i64 = 0, send_fail: i64 = 0, use_okay: i64 = 0, use_fail: i64 = 0, stop_okay: i64 = 0, stop_fail: i64 = 0 };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
