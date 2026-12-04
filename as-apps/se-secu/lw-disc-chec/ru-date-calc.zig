// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Calendar dates as YYYY-MM-DD: check one, make today's in a fixed UTC offset
// Flo: dateOkay checks shape, month and day-in-month > todayOf shifts ms by the offset, splits epoch day to year, month, day
// I/O: text or unix ms + offset minutes (caller) > bool or a 10-byte date; no I/O
// ===================================================================
const std = @import("std"); const epoc = std.time.epoch;
pub fn dateOkay(text: []const u8) bool { if (text.len != 10 or text[4] != '-' or text[7] != '-') return false; for (text, 0..) |chrz, indx| { if (indx == 4 or indx == 7) continue; if (!std.ascii.isDigit(chrz)) return false; } const year = std.fmt.parseInt(u16, text[0..4], 10) catch return false; const mont = std.fmt.parseInt(u8, text[5..7], 10) catch return false; const dayz = std.fmt.parseInt(u8, text[8..10], 10) catch return false; if (year < 1970 or mont < 1 or mont > 12 or dayz < 1) return false; return dayz <= epoc.getDaysInMonth(year, @enumFromInt(mont)); }
pub fn todayOf(buff: *[10]u8, mill: i64, tzzz_minu: i32) []const u8 { const secz: i64 = @divFloor(mill, 1000) + @as(i64, tzzz_minu) * 60; const safe: u64 = if (secz < 0) 0 else @intCast(secz); const yday = (epoc.EpochSeconds{ .secs = safe }).getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); return std.fmt.bufPrint(buff, "{d:0>4}-{d:0>2}-{d:0>2}", .{ yday.year, mday.month.numeric(), @as(u8, mday.day_index) + 1 }) catch unreachable; } // 10 bytes always fit a 4-digit year
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
