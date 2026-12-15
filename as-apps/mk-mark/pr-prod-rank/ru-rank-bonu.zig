// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Bonus and penalty points: margin, demand, price range, km, year, features
// Flo: read one value > compare with the niche settings > points (pure)
// I/O: product values + niche settings > points (whole numbers); no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const low = @import("ut-text-lowr.zig");
const CF = .{ .mill = 1_000_000, .dayz = 86_400_000, .kmid = 2 };
fn clmp(valu: i64, lowz: i64, high: i64) i64 { return @max(lowz, @min(high, valu)); }
pub fn yearOf(nowz: i64) i64 { const secs: u64 = @intCast(@max(@divTrunc(nowz, 1000), 0)); const eday = std.time.epoch.EpochSeconds{ .secs = secs }; return eday.getEpochDay().calculateYearDay().year; }
pub fn keyOf(allo: std.mem.Allocator, bran: []const u8, modl: []const u8) ![]const u8 { if (bran.len == 0 and modl.len == 0) return ""; return low.foldLow(allo, try std.fmt.allocPrint(allo, "{s} {s}", .{ bran, modl })); }
pub fn hitOf(list: []const []const u8, key: []const u8) bool { for (list) |one| { if (one.len > 1 and one[one.len - 1] == '*') { if (std.mem.startsWith(u8, key, one[0 .. one.len - 1])) return true; } else if (std.mem.eql(u8, one, key)) return true; } return false; }
pub fn margPart(publ: i64, aske: i64, nich: cfgz.Nich) i64 { if (aske <= 0 or publ <= aske) return 0; return clmp(@divTrunc((publ - aske) * @as(i64, nich.marg_maxz), @as(i64, nich.marg_full) * CF.mill), 0, nich.marg_maxz); }
pub fn demdPart(key: []const u8, nich: cfgz.Nich) i64 { if (hitOf(nich.dem1_list, key)) return nich.dem1_maxz; if (hitOf(nich.dem2_list, key)) return nich.dem2_maxz; return 0; }
pub fn rangPart(publ: i64, nich: cfgz.Nich) i64 { if (publ < @as(i64, nich.rang_lowz) * CF.mill or publ > @as(i64, nich.rang_high) * CF.mill) return 0; return nich.rang_maxz; }
pub fn kmzzPart(kmet: i64, year: i64, nowy: i64, nich: cfgz.Nich) i64 { if (kmet <= 0 or year <= 0) return 0; const expt = @max(nowy - year, 1) * @as(i64, nich.kmzz_year); return clmp(@divTrunc((expt - kmet) * CF.kmid * @as(i64, nich.kmzz_maxz), expt), 0, nich.kmzz_maxz); }
pub fn yearPart(year: i64, nowy: i64, nich: cfgz.Nich) i64 { if (year <= 0) return 0; return clmp(@as(i64, nich.year_maxz) - @max(nowy - year, 0), 0, nich.year_maxz); }
pub fn featPart(allo: std.mem.Allocator, text: []const u8, nich: cfgz.Nich) !i64 { if (text.len == 0 or nich.feat_list.len == 0) return 0; const body = try low.foldLow(allo, text); var cntz: i64 = 0;
for (nich.feat_list) |one| { var alts = std.mem.splitScalar(u8, one, '|'); while (alts.next()) |alt| { if (alt.len == 0) continue; if (std.mem.find(u8, body, try low.foldLow(allo, alt)) != null) { cntz += 1; break; } } } return clmp(cntz * @as(i64, nich.feat_each), 0, nich.feat_maxz); }
pub fn slowPart(key: []const u8, nich: cfgz.Nich) i64 { if (hitOf(nich.slow_list, key)) return nich.slow_maxz; return 0; }
pub fn mutePart(last: i64, nowz: i64, nich: cfgz.Nich) i64 { if (last > 0 and nowz - last > @as(i64, nich.mute_days) * CF.dayz) return nich.mute_maxz; return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
