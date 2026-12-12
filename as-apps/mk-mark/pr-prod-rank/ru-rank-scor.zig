// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure scoring and slot math: price vs market (0-40), freshness since the Marketplace post (0-30), sale odds from sightings + photos (0-30); which pick slot is open now in local time
// Flo: product + post time + now > three parts + reason text · now + local offset + slot hours > day + slot hour (or none yet today)
// I/O: values (caller) > Scor / ?Slot; no I/O
// ===================================================================
const std = @import("std"); const pr = @import("st-pmzz-read.zig");
pub const DAY: i64 = 86_400_000;
pub const Scor = struct { scor: i64, whyz: []const u8 };
pub const Slot = struct { dayz: []const u8, hour: u8 };
fn clmp(valu: i64, lowz: i64, high: i64) i64 { return @max(lowz, @min(high, valu)); }
// at market = 20, band % under = 40, band % over = 0; no price or market = 20
pub fn pricPart(pric: i64, mark: i64, band: u32) i64 { if (pric <= 0 or mark <= 0) return 20; const undr = @divTrunc((mark - pric) * 100, mark); return clmp(20 + @divTrunc(undr * 20, @as(i64, band)), 0, 40); }
pub fn fresPart(sent: i64, nowz: i64, fres: u32) i64 { const days = @divFloor(@max(nowz - sent, 0), DAY); const left = @as(i64, fres) - days; return clmp(@divTrunc(left * 30, @as(i64, fres)), 0, 30); }
pub fn oddsPart(sigh: i64, medi: i64) i64 { return clmp(sigh, 0, 5) * 4 + clmp(medi, 0, 10); }
pub fn scorOf(allo: std.mem.Allocator, prod: pr.Prod, sent: i64, nowz: i64, fres: u32, band: u32) !Scor { const pp = pricPart(prod.pric, prod.mark, band); const ff = fresPart(sent, nowz, fres); const oo = oddsPart(prod.sigh, prod.medi); const days = @divFloor(@max(nowz - sent, 0), DAY);
const ptxt = if (prod.pric <= 0 or prod.mark <= 0) try allocPrint(allo, "no market price +{d}", .{pp}) else if (prod.pric <= prod.mark) try allocPrint(allo, "price {d}% under market +{d}", .{ @divTrunc((prod.mark - prod.pric) * 100, prod.mark), pp }) else try allocPrint(allo, "price {d}% over market +{d}", .{ @divTrunc((prod.pric - prod.mark) * 100, prod.mark), pp });
return .{ .scor = pp + ff + oo, .whyz = try allocPrint(allo, "{s} · posted {d} days ago +{d} · seen {d}x, {d} photos +{d}", .{ ptxt, days, ff, prod.sigh, prod.medi, oo }) }; }
fn allocPrint(allo: std.mem.Allocator, comptime fmt: []const u8, args: anytype) ![]const u8 { return std.fmt.allocPrint(allo, fmt, args); }
// YYYY-MM-DD in local time
pub fn dayText(allo: std.mem.Allocator, mill: i64, utcz: i32) ![]const u8 { const secs: u64 = @intCast(@max(@divFloor(mill, 1000) + @as(i64, utcz) * 60, 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = secs }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); return allocPrint(allo, "{d:0>4}-{d:0>2}-{d:0>2}", .{ yday.year, mday.month.numeric(), mday.day_index + 1 }); }
// the latest slot hour <= the local hour now; null before the first slot of the day
pub fn slotNow(allo: std.mem.Allocator, nowz: i64, utcz: i32, list: []const u8) !?Slot { const locl = @divFloor(nowz, 1000) + @as(i64, utcz) * 60; const hour: u8 = @intCast(@mod(@divFloor(locl, 3600), 24)); var outp: ?u8 = null; for (list) |one| { if (one <= hour) outp = one; } const got = outp orelse return null; return .{ .dayz = try dayText(allo, nowz, utcz), .hour = got }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
