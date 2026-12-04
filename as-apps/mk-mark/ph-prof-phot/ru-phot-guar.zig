// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Day and week upload caps per location
// Flo: cap 0 = deny (blocked) > cap reached = hold for a later run > else pass
// I/O: Conf + cap counts (caller) > Verd (pass, hold, short code, plain reason)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const ledg = @import("st-ledg-file.zig");
pub const Verd = struct { pass: bool, hold: bool = false, code: []const u8 = "", why: []const u8 = "" };
pub fn check(conf: cfgz.Conf, caps: ledg.Caps) Verd { if (conf.uplo_dayz_maxz == 0 or conf.uplo_wekz_maxz == 0) return .{ .pass = false, .code = "deny", .why = "uploads are off for now (uplo_dayz_maxz or uplo_wekz_maxz is 0)" }; if (caps.dayz >= conf.uplo_dayz_maxz) return .{ .pass = false, .hold = true, .code = "capd", .why = "day cap reached; waits for a later day (uplo_dayz_maxz)" }; if (caps.wekz >= conf.uplo_wekz_maxz) return .{ .pass = false, .hold = true, .code = "capw", .why = "week cap reached; waits for a later day (uplo_wekz_maxz)" }; return .{ .pass = true }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
