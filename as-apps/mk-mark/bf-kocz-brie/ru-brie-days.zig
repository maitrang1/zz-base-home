// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Epoch day to YYYY-MM-DD text
// Flo: day number > calendar date > text
// I/O: day count + buffer (caller) > text slice
// ===================================================================
const std = @import("std");
pub fn dayText(buff: []u8, dayz: i64) ![]const u8 { const epsz: std.time.epoch.EpochDay = .{ .day = @intCast(@max(dayz, 0)) }; const yday = epsz.calculateYearDay(); const mday = yday.calculateMonthDay(); return std.fmt.bufPrint(buff, "{d:0>4}-{d:0>2}-{d:0>2}", .{ yday.year, mday.month.numeric(), mday.day_index + 1 }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
