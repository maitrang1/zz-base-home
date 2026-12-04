// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Calendar days and local clock from UTC milliseconds
// Flo: shift UTC ms by the zone offset > split into day + hour + minute > parse and print YYYY-MM-DD
// I/O: epoch ms + offset minutes, or text (caller) > Dayz and Locz values
// ===================================================================
const std = @import("std");
const CF = .{ .mins = 60, .secs = 1000, .yrmn = 2000, .yrmx = 2999 };
pub const Dayz = struct { year: u16, mont: u8, dayz: u8 };
pub const Locz = struct { dayz: Dayz, hour: u8, mins: u8, dayn: i64 };
pub fn locaOf(mill: i64, offs: i32) Locz { const secs: i64 = @divFloor(mill, CF.secs) + @as(i64, offs) * CF.mins; const safe: u64 = @intCast(@max(secs, 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = safe }; const eday = epsz.getEpochDay(); const yday = eday.calculateYearDay(); const mday = yday.calculateMonthDay(); const dsec = epsz.getDaySeconds(); return .{ .dayz = .{ .year = yday.year, .mont = mday.month.numeric(), .dayz = mday.day_index + 1 }, .hour = dsec.getHoursIntoDay(), .mins = dsec.getMinutesIntoHour(), .dayn = @intCast(eday.day) }; }
pub fn keyOf(dayz: Dayz) u32 { return @as(u32, dayz.year) * 10000 + @as(u32, dayz.mont) * 100 + dayz.dayz; }
fn leapYear(year: u16) bool { return (year % 4 == 0 and year % 100 != 0) or year % 400 == 0; }
pub fn dayLast(year: u16, mont: u8) u8 { return switch (mont) { 2 => if (leapYear(year)) 29 else 28, 4, 6, 9, 11 => 30, else => 31 }; }
fn digiRead(text: []const u8) ?u16 { var outp: u16 = 0; for (text) |chrz| { if (chrz < '0' or chrz > '9') return null; outp = outp * 10 + (chrz - '0'); } return outp; }
pub fn parse(text: []const u8) !Dayz { if (text.len != 10 or text[4] != '-' or text[7] != '-') return error.BadDayz; const year = digiRead(text[0..4]) orelse return error.BadDayz; const mont = digiRead(text[5..7]) orelse return error.BadDayz; const dayz = digiRead(text[8..10]) orelse return error.BadDayz; if (year < CF.yrmn or year > CF.yrmx or mont < 1 or mont > 12 or dayz < 1 or dayz > dayLast(year, @intCast(mont))) return error.BadDayz; return .{ .year = year, .mont = @intCast(mont), .dayz = @intCast(dayz) }; }
pub fn dayNum(dayz: Dayz) i64 { const year: i64 = @as(i64, dayz.year) - @intFromBool(dayz.mont <= 2); const erzz = @divFloor(year, 400); const yoez = year - erzz * 400; const mont: i64 = dayz.mont; const doyz = @divFloor(153 * (if (mont > 2) mont - 3 else mont + 9) + 2, 5) + @as(i64, dayz.dayz) - 1; const doez = yoez * 365 + @divFloor(yoez, 4) - @divFloor(yoez, 100) + doyz; return erzz * 146097 + doez - 719468; }
pub fn dayOfNum(dayn: i64) Dayz { return locaOf(dayn * 86400000, 0).dayz; }
pub fn fmtz(buff: *[10]u8, dayz: Dayz) []const u8 { return std.fmt.bufPrint(buff, "{d:0>4}-{d:0>2}-{d:0>2}", .{ dayz.year, dayz.mont, dayz.dayz }) catch ""; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
