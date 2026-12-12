// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure scoring, re-pick and slot math: price vs market, freshness since the Marketplace post, recent price drop, photos (each part's points per niche); may a product be picked again; which pick slot is open now in local time
// Flo: product + post time + now + niche settings > four parts + reason text · earlier picks + price now > new | again | done · now + local offset + slot hours > day + slot hour (or none yet today)
// I/O: values (caller) > Scor / Turn / ?Slot; no I/O
// ===================================================================
const std = @import("std"); const pr = @import("st-pmzz-read.zig"); const cfgz = @import("cf-conf-load.zig");
pub const DAY: i64 = 86_400_000;
pub const Scor = struct { scor: i64, whyz: []const u8 };
pub const Slot = struct { dayz: []const u8, hour: u8 };
// new = never picked; again = the public price fell enough since the last pick; done = leave it
pub const Turn = enum { new, again, done };
fn clmp(valu: i64, lowz: i64, high: i64) i64 { return @max(lowz, @min(high, valu)); }
// at market = half, band % under = all, band % over = 0; no price or no market = a quarter
pub fn pricPart(pric: i64, mark: i64, band: u32, maxz: u32) i64 { const top: i64 = maxz; if (pric <= 0 or mark <= 0) return @divTrunc(top, 4); const undr = @divTrunc((mark - pric) * 100, mark); return clmp(@divTrunc(top, 2) + @divTrunc(undr * @divTrunc(top, 2), @as(i64, band)), 0, top); }
pub fn fresPart(sent: i64, nowz: i64, fres: u32, maxz: u32) i64 { const days = @divFloor(@max(nowz - sent, 0), DAY); const left = @as(i64, fres) - days; return clmp(@divTrunc(left * maxz, @as(i64, fres)), 0, maxz); }
// percent the public price fell, 0 when it did not fall
pub fn dropPcnt(prev: i64, pric: i64) i64 { if (prev <= 0 or pric <= 0 or pric >= prev) return 0; return @divTrunc((prev - pric) * 100, prev); }
pub fn dropPart(pcnt: i64, band: u32, maxz: u32) i64 { return clmp(@divTrunc(pcnt * maxz, @as(i64, band)), 0, maxz); }
// 10 photos = all the points
pub fn photPart(medi: i64, maxz: u32) i64 { return @divTrunc(clmp(medi, 0, 10) * maxz, 10); }
pub fn turnOf(cntz: i64, last: i64, then: i64, pric: i64, nowz: i64, nich: cfgz.Nich) Turn { if (cntz == 0) return .new; if (cntz >= nich.redo_maxz or nowz - last < @as(i64, nich.redo_days) * DAY) return .done; if (then <= 0 or pric <= 0 or pric * 100 > then * (100 - @as(i64, nich.drop_pcnt))) return .done; return .again; }
pub fn scorOf(allo: std.mem.Allocator, prod: pr.Prod, sent: i64, nowz: i64, nich: cfgz.Nich) !Scor { const pp = pricPart(prod.pric, prod.mark, nich.pric_band, nich.pric_maxz); const ff = fresPart(sent, nowz, nich.fres_days, nich.fres_maxz); const fell = if (prod.chng > 0 and nowz - prod.chng <= @as(i64, nich.drop_days) * DAY) dropPcnt(prod.prev, prod.pric) else 0; const dd = dropPart(fell, nich.pric_band, nich.drop_maxz); const oo = photPart(prod.medi, nich.phot_maxz); const days = @divFloor(@max(nowz - sent, 0), DAY);
const ptxt = if (prod.pric <= 0) try allocPrint(allo, "no public price +{d}", .{pp}) else if (prod.mark <= 0) try allocPrint(allo, "no market price +{d}", .{pp}) else if (prod.pric <= prod.mark) try allocPrint(allo, "price {d}% under market +{d}", .{ @divTrunc((prod.mark - prod.pric) * 100, prod.mark), pp }) else try allocPrint(allo, "price {d}% over market +{d}", .{ @divTrunc((prod.pric - prod.mark) * 100, prod.mark), pp });
const dtxt = if (fell > 0) try allocPrint(allo, " · price down {d}% +{d}", .{ fell, dd }) else "";
return .{ .scor = pp + ff + dd + oo, .whyz = try allocPrint(allo, "{s} · posted {d} days ago +{d}{s} · {d} photos +{d}", .{ ptxt, days, ff, dtxt, prod.medi, oo }) }; }
fn allocPrint(allo: std.mem.Allocator, comptime fmt: []const u8, args: anytype) ![]const u8 { return std.fmt.allocPrint(allo, fmt, args); }
// YYYY-MM-DD in local time
pub fn dayText(allo: std.mem.Allocator, mill: i64, utcz: i32) ![]const u8 { const secs: u64 = @intCast(@max(@divFloor(mill, 1000) + @as(i64, utcz) * 60, 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = secs }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); return allocPrint(allo, "{d:0>4}-{d:0>2}-{d:0>2}", .{ yday.year, mday.month.numeric(), mday.day_index + 1 }); }
// the latest slot hour <= the local hour now; null before the first slot of the day
pub fn slotNow(allo: std.mem.Allocator, nowz: i64, utcz: i32, list: []const u8) !?Slot { const locl = @divFloor(nowz, 1000) + @as(i64, utcz) * 60; const hour: u8 = @intCast(@mod(@divFloor(locl, 3600), 24)); var outp: ?u8 = null; for (list) |one| { if (one <= hour) outp = one; } const got = outp orelse return null; return .{ .dayz = try dayText(allo, nowz, utcz), .hour = got }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
