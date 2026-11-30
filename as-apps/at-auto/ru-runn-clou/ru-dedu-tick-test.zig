// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-dedu-tick.zig
// Flo: first sight misses > second hits > different ids stay apart > the ring forgets the oldest
// I/O: tick id text > bool
// ===================================================================
const std = @import("std"); const dedu = @import("ru-dedu-tick.zig");
test "same id twice is a duplicate, a new id is not" { var dd: dedu.Dedu = .{}; const io = std.testing.io; try std.testing.expect(!dedu.seenChec(&dd, io, "tick-1")); try std.testing.expect(dedu.seenChec(&dd, io, "tick-1")); try std.testing.expect(!dedu.seenChec(&dd, io, "tick-2")); try std.testing.expect(dedu.seenChec(&dd, io, "tick-2")); }
test "an empty id is stored like any other" { var dd: dedu.Dedu = .{}; const io = std.testing.io; try std.testing.expect(!dedu.seenChec(&dd, io, "")); try std.testing.expect(dedu.seenChec(&dd, io, "")); }
test "the ring forgets the oldest id after 256 newer ones" { var dd: dedu.Dedu = .{}; const io = std.testing.io; var bufz: [32]u8 = undefined; try std.testing.expect(!dedu.seenChec(&dd, io, "first")); var inde: usize = 0; while (inde < 256) : (inde += 1) { const idzz = try std.fmt.bufPrint(&bufz, "id-{d}", .{inde}); try std.testing.expect(!dedu.seenChec(&dd, io, idzz)); } try std.testing.expect(!dedu.seenChec(&dd, io, "first")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
