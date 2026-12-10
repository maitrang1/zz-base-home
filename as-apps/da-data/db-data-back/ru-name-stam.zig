// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure name helpers: clash names in the trash, the local time stamp
// Flo: target + stamp + n > clash name · now + utc minutes > yyMMdd_HHmmss
// I/O: text in > text out (arena owned); pure, no I/O
// ===================================================================
const std = @import("std");
// clash: a_<stamp>.jpg, then a_<stamp>-2.jpg, -3 ... (sy-sync-rule §4)
pub fn clashName(allo: std.mem.Allocator, path: []const u8, stamp: []const u8, numz: u32) ![]const u8 { const base = std.fs.path.basename(path); const dirz = path[0 .. path.len - base.len]; const dotz = std.mem.lastIndexOfScalar(u8, base, '.'); const stem = if (dotz) |at| (if (at > 0) base[0..at] else base) else base; const extn = if (dotz) |at| (if (at > 0) base[at..] else "") else ""; if (numz < 2) return std.fmt.allocPrint(allo, "{s}{s}_{s}{s}", .{ dirz, stem, stamp, extn }); return std.fmt.allocPrint(allo, "{s}{s}_{s}-{d}{s}", .{ dirz, stem, stamp, numz, extn }); }
// yyMMdd_HHmmss in local time (UTC + utcz minutes)
pub fn stampOf(buff: *[13]u8, mill: i64, utcz: i32) []const u8 { const secs: u64 = @intCast(@max(@divFloor(mill, 1000) + @as(i64, utcz) * 60, 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = secs }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); const dsec = epsz.getDaySeconds(); return std.fmt.bufPrint(buff, "{d:0>2}{d:0>2}{d:0>2}_{d:0>2}{d:0>2}{d:0>2}", .{ yday.year % 100, mday.month.numeric(), mday.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour(), dsec.getSecondsIntoMinute() }) catch unreachable; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
