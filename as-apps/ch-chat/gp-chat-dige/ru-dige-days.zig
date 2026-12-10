// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Local calendar days: parse and print YYYY-MM-DD, a day's UTC time window, the local day of a time
// Flo: text <> day number (days since 1970-01-01, civil calendar) > window [00:00, 24:00) local, as UTC ms
// I/O: day text / ms + utcz_mins > day number / text / window; null on a bad day
// ===================================================================
const std = @import("std");
const CF = .{ .dayz = 86_400_000, .minz = 1970, .maxz = 9999 };
pub const Wind = struct { from: i64, toto: i64 };
// Howard Hinnant's days_from_civil / civil_from_days
fn daysFrom(year: i64, mont: i64, dayz: i64) i64 { const yy = if (mont <= 2) year - 1 else year; const era = @divFloor(yy, 400); const yoe = yy - era * 400; const mp = @mod(mont + 9, 12); const doy = @divFloor(153 * mp + 2, 5) + dayz - 1; const doe = yoe * 365 + @divFloor(yoe, 4) - @divFloor(yoe, 100) + doy; return era * 146097 + doe - 719468; }
fn leap(year: i64) bool { return (@mod(year, 4) == 0 and @mod(year, 100) != 0) or @mod(year, 400) == 0; }
fn monthLen(year: i64, mont: i64) i64 { const lens = [_]i64{ 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }; if (mont == 2 and leap(year)) return 29; return lens[@intCast(mont - 1)]; }
fn numOf(text: []const u8) ?i64 { for (text) |chr| { if (!std.ascii.isDigit(chr)) return null; } return std.fmt.parseInt(i64, text, 10) catch null; }
pub fn dayParse(text: []const u8) ?i64 { if (text.len != 10 or text[4] != '-' or text[7] != '-') return null; const year = numOf(text[0..4]) orelse return null; const mont = numOf(text[5..7]) orelse return null; const dayz = numOf(text[8..10]) orelse return null; if (year < CF.minz or year > CF.maxz or mont < 1 or mont > 12 or dayz < 1 or dayz > monthLen(year, mont)) return null; return daysFrom(year, mont, dayz); }
pub fn dayText(buff: *[10]u8, days: i64) []const u8 { const zz = days + 719468; const era = @divFloor(zz, 146097); const doe = zz - era * 146097; const yoe = @divFloor(doe - @divFloor(doe, 1460) + @divFloor(doe, 36524) - @divFloor(doe, 146096), 365); const doy = doe - (365 * yoe + @divFloor(yoe, 4) - @divFloor(yoe, 100)); const mp = @divFloor(5 * doy + 2, 153); const dayz = doy - @divFloor(153 * mp + 2, 5) + 1; const mont = if (mp < 10) mp + 3 else mp - 9; const year = yoe + era * 400 + @as(i64, if (mont <= 2) 1 else 0);
return std.fmt.bufPrint(buff, "{d:0>4}-{d:0>2}-{d:0>2}", .{ @as(u64, @intCast(@max(year, 0))), @as(u64, @intCast(mont)), @as(u64, @intCast(dayz)) }) catch unreachable; }
pub fn window(days: i64, utcz: i32) Wind { const from = days * CF.dayz - @as(i64, utcz) * 60_000; return .{ .from = from, .toto = from + CF.dayz }; }
pub fn dayOf(mill: i64, utcz: i32) i64 { return @divFloor(mill + @as(i64, utcz) * 60_000, CF.dayz); }
// local hour 0-23 of a time
pub fn hourOf(mill: i64, utcz: i32) u8 { return @intCast(@divFloor(@mod(mill + @as(i64, utcz) * 60_000, CF.dayz), 3_600_000)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
