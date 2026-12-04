// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the human-like wait
// Flo: draws stay in min..max > median near the setting > per host wait only after a call > other hosts do not wait
// I/O: ru-pace-wait.zig only
// Run: zig build test -Dfile=ru-pace-wait-test.zig
// ===================================================================
const std = @import("std"); const pacz = @import("ru-pace-wait.zig");
test "draws stay inside min..max and the median sits near the setting" { var prng: std.Random.DefaultPrng = .init(42); const rand = prng.random(); var list: [2001]u32 = undefined; for (&list) |*each| { each.* = pacz.dela(rand, 6000, 3000, 30000); try std.testing.expect(each.* >= 3000 and each.* <= 30000); } std.mem.sort(u32, &list, {}, std.sort.asc(u32)); const medi = list[1000]; try std.testing.expect(medi > 5000 and medi < 7000); try std.testing.expect(list[0] < list[2000]); }
test "only the same host waits, and only after a call" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); var pace: pacz.Pace = .{}; const iozz = std.testing.io; const t0 = pacz.nowMill(iozz); pace.before(iozz, "a.vn"); try pace.after(ar.allocator(), iozz, "a.vn", 300); pace.before(iozz, "b.vn"); const t1 = pacz.nowMill(iozz); try std.testing.expect(t1 - t0 < 250); pace.before(iozz, "a.vn"); const t2 = pacz.nowMill(iozz); try std.testing.expect(t2 - t0 >= 280); try std.testing.expect(pace.wait_mill > 0); try pace.after(ar.allocator(), iozz, "a.vn", 0); try std.testing.expectEqual(@as(usize, 1), pace.list.items.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
