// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Cost per result: per 1000 views, per lead, per order, plus day text conversion
// Flo: integer math only, round half up; no count = -1 (shown as "-")
// I/O: cost + counts (caller) > whole money units or -1
// ===================================================================
const std = @import("std");
pub const MILL: i64 = 1000;
fn perz(cost: i64, cntz: i64, scal: i64) i64 { if (cntz <= 0 or cost < 0) return -1; const num: i128 = @as(i128, cost) * scal * 2 + cntz; return @intCast(@divFloor(num, @as(i128, cntz) * 2)); }
pub fn cpmz(cost: i64, view: i64) i64 { return perz(cost, view, MILL); }
pub fn cplz(cost: i64, lead: i64) i64 { return perz(cost, lead, 1); }
pub fn cpoz(cost: i64, ordr: i64) i64 { return perz(cost, ordr, 1); }
pub fn showz(allo: std.mem.Allocator, valu: i64) ![]const u8 { if (valu < 0) return "-"; return std.fmt.allocPrint(allo, "{d}", .{valu}); }
pub fn dayText(buff: []u8, dayz: i64) ![]const u8 { const epsz: std.time.epoch.EpochDay = .{ .day = @intCast(@max(dayz, 0)) }; const yday = epsz.calculateYearDay(); const mday = yday.calculateMonthDay(); return std.fmt.bufPrint(buff, "{d:0>4}-{d:0>2}-{d:0>2}", .{ yday.year, mday.month.numeric(), mday.day_index + 1 }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
