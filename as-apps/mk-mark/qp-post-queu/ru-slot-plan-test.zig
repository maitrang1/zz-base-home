// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the calendar: inside the window, before it, after it, gap after the last slot, day cap rolls to the next day, local offset
// Flo: now + taken + channel + offset > slotNext > exact UTC ms
// I/O: none (pure)
// Run: zig build test -Dfile=ru-slot-plan-test.zig
// ===================================================================
const std = @import("std"); const sp = @import("ru-slot-plan.zig"); const cfgz = @import("cf-conf-load.zig"); const tt = std.testing;
const H: i64 = 3_600_000; const M: i64 = 60_000; const D: i64 = 86_400_000;
const DAY0: i64 = 20_000 * D; // a UTC midnight
const CHAN: cfgz.Chan = .{ .day_maxz = 2, .hour_from = 8, .hour_toto = 21, .gap_mins = 60 };
test "UTC (offset 0): inside the window = now; before = 08:00; after = next day 08:00" { try tt.expectEqual(DAY0 + 10 * H, sp.slotNext(DAY0 + 10 * H, &.{}, CHAN, 0)); try tt.expectEqual(DAY0 + 8 * H, sp.slotNext(DAY0 + 3 * H, &.{}, CHAN, 0)); try tt.expectEqual(DAY0 + D + 8 * H, sp.slotNext(DAY0 + 21 * H, &.{}, CHAN, 0)); }
test "gap after the last slot; day cap rolls to the next day" { try tt.expectEqual(DAY0 + 11 * H, sp.slotNext(DAY0 + 10 * H, &.{DAY0 + 10 * H}, CHAN, 0)); try tt.expectEqual(DAY0 + D + 8 * H, sp.slotNext(DAY0 + 10 * H, &.{ DAY0 + 9 * H, DAY0 + 10 * H }, CHAN, 0)); try tt.expectEqual(DAY0 + 10 * H + 30 * M, sp.slotNext(DAY0 + 10 * H + 30 * M, &.{DAY0 + 9 * H}, CHAN, 0)); }
test "local offset +7 h: 08:00 local = 01:00 UTC; the local day decides the cap" { try tt.expectEqual(DAY0 + 1 * H, sp.slotNext(DAY0 - 2 * H, &.{}, CHAN, 420)); const one = sp.slotNext(DAY0 + 15 * H, &.{}, CHAN, 420); try tt.expectEqual(DAY0 + D + 1 * H, one); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
