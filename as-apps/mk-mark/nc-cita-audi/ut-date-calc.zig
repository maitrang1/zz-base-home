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
pub fn fmtz(buff: *[10]u8, dayz: Dayz) []const u8 { return std.fmt.bufPrint(buff, "{d:0>4}-{d:0>2}-{d:0>2}", .{ dayz.year, dayz.mont, dayz.dayz }) catch ""; }
pub fn numOf(dayz: Dayz) i64 { const yeaz: i64 = @as(i64, dayz.year) - (if (dayz.mont <= 2) @as(i64, 1) else 0); const era = @divFloor(yeaz, 400); const yoe = yeaz - era * 400; const mpz: i64 = @mod(@as(i64, dayz.mont) + 9, 12); const doy = @divFloor(153 * mpz + 2, 5) + @as(i64, dayz.dayz) - 1; const doe = yoe * 365 + @divFloor(yoe, 4) - @divFloor(yoe, 100) + doy; return era * 146097 + doe - 719468; }
pub fn weekOf(dayn: i64) u8 { return @intCast(@mod(dayn + 3, 7)); }
pub fn fromNum(num: i64) Dayz { const eday: std.time.epoch.EpochDay = .{ .day = @intCast(@max(num, 0)) }; const yday = eday.calculateYearDay(); const mday = yday.calculateMonthDay(); return .{ .year = yday.year, .mont = mday.month.numeric(), .dayz = mday.day_index + 1 }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
