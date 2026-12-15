// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure scoring: four base parts plus bonuses and penalties (points per niche)
// Flo: product + first-seen time + now + niche settings > base parts > bonuses > total + reason text
// I/O: values (caller) > Scor; no I/O
// ===================================================================
const std = @import("std"); const pr = @import("st-pmzz-read.zig"); const cfgz = @import("cf-conf-load.zig"); const bo = @import("ru-rank-bonu.zig");
pub const DAY: i64 = 86_400_000;
pub const Scor = struct { scor: i64, whyz: []const u8 };
fn clmp(valu: i64, lowz: i64, high: i64) i64 { return @max(lowz, @min(high, valu)); }
// at market = half, band % under = all, band % over = 0; no price or no market = a quarter
pub fn pricPart(pric: i64, mark: i64, band: u32, maxz: u32) i64 { const top: i64 = maxz; if (pric <= 0 or mark <= 0) return @divTrunc(top, 4); const undr = @divTrunc((mark - pric) * 100, mark); return clmp(@divTrunc(top, 2) + @divTrunc(undr * @divTrunc(top, 2), @as(i64, band)), 0, top); }
pub fn fresPart(since: i64, nowz: i64, fres: u32, maxz: u32) i64 { const days = @divFloor(@max(nowz - since, 0), DAY); const left = @as(i64, fres) - days; return clmp(@divTrunc(left * maxz, @as(i64, fres)), 0, maxz); }
// percent the public price fell, 0 when it did not fall
pub fn dropPcnt(prev: i64, pric: i64) i64 { if (prev <= 0 or pric <= 0 or pric >= prev) return 0; return @divTrunc((prev - pric) * 100, prev); }
pub fn dropPart(pcnt: i64, band: u32, maxz: u32) i64 { return clmp(@divTrunc(pcnt * maxz, @as(i64, band)), 0, maxz); }
// 10 photos = all the points
pub fn photPart(medi: i64, maxz: u32) i64 { return @divTrunc(clmp(medi, 0, 10) * maxz, 10); }
pub fn scorOf(allo: std.mem.Allocator, prod: pr.Prod, since: i64, nowz: i64, nich: cfgz.Nich) !Scor { const cheap = prod.pric > 0 and prod.mark > 0 and prod.pric * 100 < prod.mark * @as(i64, 100 - nich.undr_cut); const pp = if (cheap) 0 else pricPart(prod.pric, prod.mark, nich.pric_band, nich.pric_maxz); const ff = fresPart(since, nowz, nich.fres_days, nich.fres_maxz); const fell = if (prod.chng > 0 and nowz - prod.chng <= @as(i64, nich.drop_days) * DAY) dropPcnt(prod.prev, prod.pric) else 0; const dd = dropPart(fell, nich.pric_band, nich.drop_maxz); const oo = photPart(prod.medi, nich.phot_maxz); const days = @divFloor(@max(nowz - since, 0), DAY);
const ptxt = if (prod.pric <= 0) try allocPrint(allo, "no public price +{d}", .{pp}) else if (prod.mark <= 0) try allocPrint(allo, "no market price +{d}", .{pp}) else if (prod.pric <= prod.mark) try allocPrint(allo, "price {d}% under market +{d}", .{ @divTrunc((prod.mark - prod.pric) * 100, prod.mark), pp }) else try allocPrint(allo, "price {d}% over market +{d}", .{ @divTrunc((prod.pric - prod.mark) * 100, prod.mark), pp });
const dtxt = if (fell > 0) try allocPrint(allo, " · price down {d}% +{d}", .{ fell, dd }) else "";
const key = try bo.keyOf(allo, prod.bran, prod.modl); const nowy = bo.yearOf(nowz); const mm = bo.margPart(prod.pric, prod.aske, nich); const dm = bo.demdPart(key, nich); const rr = bo.rangPart(prod.pric, nich); const kk = bo.kmzzPart(prod.kmet, prod.year, nowy, nich); const yy = bo.yearPart(prod.year, nowy, nich); const ft = try bo.featPart(allo, prod.text, nich); const sl = bo.slowPart(key, nich); const mu = bo.mutePart(prod.last, nowz, nich);
var whyz = try allocPrint(allo, "{s} · seen {d} days +{d}{s} · {d} photos +{d}", .{ ptxt, days, ff, dtxt, prod.medi, oo }); for ([_]struct { []const u8, i64 }{ .{ "margin", mm }, .{ "demand", dm }, .{ "price range", rr }, .{ "low km", kk }, .{ "year", yy }, .{ "features", ft }, .{ "slow seller", -sl }, .{ "silent seller", -mu } }) |one| { if (one[1] != 0) whyz = try allocPrint(allo, "{s} · {s} {s}{d}", .{ whyz, one[0], if (one[1] > 0) "+" else "", one[1] }); }
return .{ .scor = pp + ff + dd + oo + mm + dm + rr + kk + yy + ft - sl - mu, .whyz = whyz }; }
fn allocPrint(allo: std.mem.Allocator, comptime fmt: []const u8, args: anytype) ![]const u8 { return std.fmt.allocPrint(allo, fmt, args); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
