// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the folder for a new partner file: keep filling the newest partner's folder, then start a new random one
// Flo: newest row's folder > still room (count < fold_size_maxz) and a valid name > use it | else draw random 4-char names until one is unused
// I/O: Dbzz (inside the caller's transaction) + Io random + Conf > folder name (arena owned); KeyClash after too many draws
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const sqli = @import("st-part-sqli.zig"); const rows = @import("st-part-rows.zig"); const pubi = @import("id-pubi-keyz.zig");
const CF = .{ .tryz = 50 };
pub fn foldPick(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf) ![]const u8 { if (try rows.foldLast(dbzz, allo)) |last| { if (pubi.foldOkay(last) and try rows.foldCount(dbzz, last) < @as(i64, conf.fold_size_maxz)) return last; } var tryz: u32 = 0; while (tryz < CF.tryz) : (tryz += 1) { const name = pubi.foldMake(iozz); if (try rows.foldCount(dbzz, &name) == 0) return allo.dupe(u8, &name); } return error.KeyClash; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
