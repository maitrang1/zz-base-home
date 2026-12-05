// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the folder for a new partner file: aNNN/bNNN/cNNN, the highest folder while it has room, else the next one
// Flo: highest valid folder name in the rows > count < fold_size_maxz > reuse | else c+1, a full c rolls to b+1 (c000), a full b rolls to a+1 (b000/c000) | every level full = FoldFull
// I/O: Dbzz (inside the caller's transaction) + Conf > folder name (arena owned); FoldFull
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const sqli = @import("st-part-sqli.zig"); const rows = @import("st-part-rows.zig"); const pubi = @import("id-pubi-keyz.zig");
pub fn foldPick(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, conf: cfgz.Conf) ![]const u8 { const maxz: u16 = @intCast(conf.fold_size_maxz); var nums: [3]u16 = .{ 0, 0, 0 }; if (try rows.foldTop(dbzz, allo)) |top| { nums = pubi.foldNums(top) orelse return error.BadFold; if (try rows.foldCount(dbzz, top) >= maxz) { var lvlz: usize = 3; while (lvlz > 0) { lvlz -= 1; if (nums[lvlz] + 1 < maxz) { nums[lvlz] += 1; for (lvlz + 1..3) |low| nums[low] = 0; break; } } else return error.FoldFull; } } const text = pubi.foldText(nums); return allo.dupe(u8, &text); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
