// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Price band rules: the median of a list of prices, and whether one price is a likely typo against that median
// Flo: medi: sort a copy > middle (even = the lower of the two middles' mean, rounded down) | typo: price over fact x or under 1/fact of the median
// I/O: prices (caller) > median, bool; pure
// ===================================================================
const std = @import("std");
pub fn medi(allo: std.mem.Allocator, pric: []const i64) !i64 { if (pric.len == 0) return 0; const copy = try allo.dupe(i64, pric); defer allo.free(copy); std.mem.sort(i64, copy, {}, std.sort.asc(i64)); const half = copy.len / 2; if (copy.len % 2 == 1) return copy[half]; return @divFloor(copy[half - 1] + copy[half], 2); }
// the public price of one post: its own pric_publ, else the seller's pric_priv x pcnt% rounded up to a whole million (pcnt 0 = off); 0 = none
pub fn publ(own: i64, priv: i64, pcnt: u32) i64 { if (own > 0) return own; if (priv <= 0 or priv > 1_000_000_000_000 or pcnt == 0) return 0; return @divFloor(priv * pcnt + 100_000_000 - 1, 100_000_000) * 1_000_000; }
// "thu xuống 20": a price under 1/10 of the one before it is money off that price; with nothing before, under 30 triệu is no car price (owner 2026-12-12)
pub fn drop(old: i64, new: i64) i64 { if (old > 0 and new > 0 and new < @divTrunc(old, 10)) return old - new; if (old <= 0 and new < 30_000_000) return 0; return new; }
pub fn typo(pric: i64, med: i64, fact: u32) bool { if (pric <= 0 or med <= 0) return false; const fac: i64 = fact; return pric > med * fac or pric * fac < med; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
