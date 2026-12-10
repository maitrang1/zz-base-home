// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Time helpers: now, RFC 3339 text, typed dates
// Flo: now(io) > epoch seconds > civil date (std.time.epoch) > fixed-width text ; text "YYYY-MM-DD[THH:MM[:SS]Z]" > epoch seconds
// I/O: io, epoch seconds or milliseconds, date text > i64 ms / formatted slices in a caller buffer / ?i64 seconds
// ===================================================================
pub const std = @import("std");
pub const ep = std.time.epoch;
pub fn nowMs(io: std.Io) i64 {
return std.Io.Clock.real.now(io).toMilliseconds();
}
pub const Civil = struct { y: u16, mo: u8, d: u8, h: u8, mi: u8, s: u8 };
pub fn civil(secs: i64) Civil {
const clamped: u64 = @intCast(@max(secs, 0));
const es = ep.EpochSeconds{ .secs = clamped };
const yd = es.getEpochDay().calculateYearDay();
const md = yd.calculateMonthDay();
const ds = es.getDaySeconds();
return .{ .y = yd.year, .mo = md.month.numeric(), .d = @as(u8, md.day_index) + 1, .h = ds.getHoursIntoDay(), .mi = ds.getMinutesIntoHour(), .s = ds.getSecondsIntoMinute() };
}
pub fn rfc3339(buf: *[20]u8, secs: i64) []const u8 {
const c = civil(secs);
return std.fmt.bufPrint(buf, "{d:0>4}-{d:0>2}-{d:0>2}T{d:0>2}:{d:0>2}:{d:0>2}Z", .{ c.y, c.mo, c.d, c.h, c.mi, c.s }) catch unreachable;
}
pub fn day(buf: *[10]u8, secs: i64) []const u8 {
const c = civil(secs);
return std.fmt.bufPrint(buf, "{d:0>4}-{d:0>2}-{d:0>2}", .{ c.y, c.mo, c.d }) catch unreachable;
}
pub fn fileStamp(buf: *[13]u8, secs: i64) []const u8 {
const c = civil(secs);
return std.fmt.bufPrint(buf, "{d:0>2}{d:0>2}{d:0>2}_{d:0>2}{d:0>2}{d:0>2}", .{ c.y % 100, c.mo, c.d, c.h, c.mi, c.s }) catch unreachable;
}
pub fn num(s: []const u8) ?u32 {
if (s.len == 0) return null;
for (s) |ch| if (ch < '0' or ch > '9') return null;
return std.fmt.parseInt(u32, s, 10) catch null;
}
pub fn daysFrom(y: i64, m: i64, d: i64) i64 {
const yy = if (m <= 2) y - 1 else y;
const era = @divFloor(yy, 400);
const yoe = yy - era * 400;
const mp = @mod(m + 9, 12);
const doy = @divFloor(153 * mp + 2, 5) + d - 1;
const doe = yoe * 365 + @divFloor(yoe, 4) - @divFloor(yoe, 100) + doy;
return era * 146097 + doe - 719468;
}
pub fn parse(text: []const u8) ?i64 {
const t = std.mem.trim(u8, text, " \t\"'");
if (t.len < 10 or t[4] != '-' or t[7] != '-') return null;
const y = num(t[0..4]) orelse return null;
const mo = num(t[5..7]) orelse return null;
const d = num(t[8..10]) orelse return null;
if (mo < 1 or mo > 12 or d < 1 or d > ep.getDaysInMonth(@intCast(y), @enumFromInt(mo))) return null;
var secs: i64 = daysFrom(y, mo, d) * 86400;
if (t.len == 10) return secs;
if ((t[10] != 'T' and t[10] != ' ') or t.len < 16 or t[13] != ':') return null;
const h = num(t[11..13]) orelse return null;
const mi = num(t[14..16]) orelse return null;
var s: u32 = 0;
var rest = t[16..];
if (rest.len >= 3 and rest[0] == ':') {
s = num(rest[1..3]) orelse return null;
rest = rest[3..];
}
if (!(rest.len == 0 or std.mem.eql(u8, rest, "Z"))) return null;
if (h > 23 or mi > 59 or s > 59) return null;
secs += @as(i64, h) * 3600 + @as(i64, mi) * 60 + s;
return secs;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
