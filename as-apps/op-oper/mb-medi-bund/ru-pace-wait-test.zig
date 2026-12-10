// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for human-pace waits and retry backoff: bounds, heavy tail, short/long mix, never constant, seed decides the series
// Flo: fixed seed > 2000 draws > assert bounds, spread, long share; backoff doubling + day cap
// I/O: pure
// Run: zig build test -Dfile=ru-pace-wait-test.zig
// ===================================================================
const std = @import("std"); const pw = @import("ru-pace-wait.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing;
const CONF: cfgz.Conf = .{ .pace_shor_mill = 2500, .pace_long_mill = 20000, .pace_long_pcnt = 20 };
test "waits stay in bounds, vary, and about 20% are long" { var pace = pw.Pace.init(@splat(7), CONF); var long: u32 = 0; var minz: u32 = std.math.maxInt(u32); var maxz: u32 = 0; var seen = std.AutoHashMapUnmanaged(u32, void).empty; defer seen.deinit(tt.allocator); for (0..2000) |_| { const wait = pace.next(); try tt.expect(wait >= 2500 / 3 and wait <= 20000 * 4); if (wait > 10000) long += 1; minz = @min(minz, wait); maxz = @max(maxz, wait); try seen.put(tt.allocator, wait, {}); }
try tt.expect(long > 250 and long < 550); try tt.expect(maxz > minz * 5); try tt.expect(seen.count() > 500); }
test "the same seed gives the same series, another seed another one" { var one = pw.Pace.init(@splat(1), CONF); var two = pw.Pace.init(@splat(1), CONF); var thr = pw.Pace.init(@splat(2), CONF); var same = true; var diff = false; for (0..20) |_| { const aaa = one.next(); if (aaa != two.next()) same = false; if (aaa != thr.next()) diff = true; } try tt.expect(same and diff); }
test "backoff doubles per try and stops at one day" { try tt.expectEqual(@as(i64, 600_000), pw.backMill(600, 1)); try tt.expectEqual(@as(i64, 1_200_000), pw.backMill(600, 2)); try tt.expectEqual(@as(i64, 2_400_000), pw.backMill(600, 3)); try tt.expectEqual(@as(i64, 86_400_000), pw.backMill(600, 30)); try tt.expectEqual(@as(i64, 600_000), pw.backMill(600, 0)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
