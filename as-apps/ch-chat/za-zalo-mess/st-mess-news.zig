// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Is new data still coming in (D16): daytime minutes since the newest captured message
// Flo: shift both times to local > add up the overlap with every day's open hours
// I/O: times in ms + UTC offset + day hours > minutes (nights never count; at most the last 30 days)
// ===================================================================
const std = @import("std");
const CF = .{ .dayms = 86400000, .hourms = 3600000, .minz = 60000, .backz = 30 };
pub fn quietMin(last: i64, nowz: i64, plus: i32, hours: [2]u32) i64 { if (last <= 0 or nowz <= last) return 0; const shft = @as(i64, plus) * CF.hourms; const from = last + shft; const till = nowz + shft; var day = @max(@divFloor(from, CF.dayms), @divFloor(till, CF.dayms) - CF.backz); var sum: i64 = 0; while (day <= @divFloor(till, CF.dayms)) : (day += 1) { const open = day * CF.dayms + @as(i64, hours[0]) * CF.hourms; const shut = day * CF.dayms + @as(i64, hours[1]) * CF.hourms; sum += @max(0, @min(till, shut) - @max(from, open)); } return @divTrunc(sum, CF.minz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
