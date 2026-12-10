// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: ISO weeks in local time: the week a moment falls in, "YYYY-Www" to a week, a week to its text; Monday 00:00 local to the next Monday
// Flo: ms UTC + utc minutes > local day > Monday > Thursday's year = ISO year > week number · text > Jan 4 > Monday of week 1 > + weeks > round-trip check
// I/O: numbers and text in > Week out; pure, no I/O
// ===================================================================
const std = @import("std");
const CF = .{ .dayz = 86_400 };
// from / toto = UTC ms of Monday 00:00 local and the next Monday (toto not included)
pub const Week = struct { year: u16, week: u8, from: i64, toto: i64 };
// days since 1970-01-01 for a civil date (proleptic Gregorian)
pub fn daysOf(year: i64, mont: i64, dayz: i64) i64 { const yy = if (mont <= 2) year - 1 else year; const era = @divFloor(yy, 400); const yoe = yy - era * 400; const mp = @mod(mont + 9, 12); const doy = @divFloor(153 * mp + 2, 5) + dayz - 1; const doe = yoe * 365 + @divFloor(yoe, 4) - @divFloor(yoe, 100) + doy; return era * 146_097 + doe - 719_468; }
fn yearOf(day: i64) i64 { const epsz: std.time.epoch.EpochDay = .{ .day = @intCast(day) }; return epsz.calculateYearDay().year; }
fn weekAt(mond: i64, utcz: i32) Week { const thur = mond + 3; const year = yearOf(thur); const week = @divFloor(thur - daysOf(year, 1, 1), 7) + 1; const shft = @as(i64, utcz) * 60; return .{ .year = @intCast(year), .week = @intCast(week), .from = (mond * CF.dayz - shft) * 1000, .toto = ((mond + 7) * CF.dayz - shft) * 1000 }; }
// the ISO week a moment (UTC ms) falls in, in local time
pub fn weekOf(mill: i64, utcz: i32) Week { const day = @divFloor(@divFloor(mill, 1000) + @as(i64, utcz) * 60, CF.dayz); const wday = @mod(day + 3, 7); return weekAt(day - wday, utcz); }
// "2026-W49" > Week; null when the text is bad or the week does not exist (W53 in a 52-week year)
pub fn weekPars(text: []const u8, utcz: i32) ?Week { if (text.len != 8 or text[4] != '-' or text[5] != 'W') return null; const year = std.fmt.parseInt(u16, text[0..4], 10) catch return null; const week = std.fmt.parseInt(u8, text[6..8], 10) catch return null; if (year < 1971 or week < 1 or week > 53) return null; const jan4 = daysOf(year, 1, 4); const mond = jan4 - @mod(jan4 + 3, 7) + (@as(i64, week) - 1) * 7; const outp = weekAt(mond, utcz); if (outp.year != year or outp.week != week) return null; return outp; }
pub fn weekText(buff: *[8]u8, week: Week) []const u8 { return std.fmt.bufPrint(buff, "{d:0>4}-W{d:0>2}", .{ week.year, week.week }) catch unreachable; }
// the last full week before the one "now" falls in
pub fn weekLast(nowz: i64, utcz: i32) Week { return weekOf(nowz - 7 * CF.dayz * 1000, utcz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
