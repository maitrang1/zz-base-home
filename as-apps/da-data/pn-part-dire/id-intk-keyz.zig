// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Internal partner key: 63-bit integer, time-ordered, never shown
// Flo: ms since fixed epoch (clock-back guard) > shift 21 > add 21 random bits
// I/O: Io clock and random (caller) > i64 key >= 0
// ===================================================================
const std = @import("std");
pub const CF = .{ .epoc = 1767225600000, .rbit = 21, .tbit = 42 };
pub const Gene = struct { last: i64 = 0 };
pub fn intkFrom(gene: *Gene, iozz: std.Io, nowz: i64) !i64 { var msec: i64 = nowz - CF.epoc; if (msec < 0) return error.ClockBad; if (msec < gene.last) msec = gene.last; if (msec >= (@as(i64, 1) << CF.tbit)) return error.ClockBad; gene.last = msec; var rndz: [4]u8 = undefined; iozz.random(&rndz); const rand: i64 = std.mem.readInt(u32, &rndz, .little) & ((@as(u32, 1) << CF.rbit) - 1); return (msec << CF.rbit) | rand; }
pub fn intkMake(gene: *Gene, iozz: std.Io) !i64 { const nowz: i64 = @intCast(std.Io.Clock.real.now(iozz).toMilliseconds()); return intkFrom(gene, iozz, nowz); }
pub fn intkMill(keyz: i64) i64 { return (keyz >> CF.rbit) + CF.epoc; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
