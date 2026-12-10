// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Human-pace waits between downloads (hu-huma-pace.txt 1-2): log-logistic, about 80% short and 20% long, CSPRNG seeded from the OS; retry backoff
// Flo: seed from io.random > per wait: pick short or long (pace_long_pcnt) > log-logistic draw around the median > clamp to [median/3, median*4]; backoff = base * 2^(tries-1), max 1 day
// I/O: Conf pace keys + seed (caller) > wait in ms; pure except seedNew
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .shap = 3.5, .lowd = 3, .higm = 4, .dayz = 86_400_000 };
pub const Pace = struct { rand: std.Random.DefaultCsprng, shor: u32, long: u32, pcnt: u32,
pub fn init(seed: [32]u8, conf: cfgz.Conf) Pace { return .{ .rand = std.Random.DefaultCsprng.init(seed), .shor = conf.pace_shor_mill, .long = conf.pace_long_mill, .pcnt = conf.pace_long_pcnt }; }
// log-logistic with median m and shape b: x = m * (u / (1 - u))^(1/b); heavy right tail, never uniform or Gaussian
pub fn next(self: *Pace) u32 { const rnd = self.rand.random(); const medn: f64 = @floatFromInt(if (rnd.uintLessThan(u32, 100) < self.pcnt) self.long else self.shor); var unif = rnd.float(f64); unif = std.math.clamp(unif, 1e-6, 1.0 - 1e-6); const draw = medn * std.math.pow(f64, unif / (1.0 - unif), 1.0 / CF.shap); const clmp = std.math.clamp(draw, medn / CF.lowd, medn * CF.higm); return @intFromFloat(@round(clmp)); } };
// 32 bytes from the OS CSPRNG; the first 4 go to the log as a seed hint
pub fn seedNew(iozz: std.Io) [32]u8 { var seed: [32]u8 = undefined; iozz.random(&seed); return seed; }
// wait before the next try of a failed item: base * 2^(tries-1), capped at one day
pub fn backMill(base_secs: u32, tryz: i64) i64 { const shft: u6 = @intCast(std.math.clamp(tryz - 1, 0, 20)); const mill = @as(i64, base_secs) * 1000 * (@as(i64, 1) << shft); return @min(mill, CF.dayz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
