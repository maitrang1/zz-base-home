// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-evnt-body: event id and exact body
// Flo: Item + kind > Evnt
// I/O: in-memory values (tests) > pass or fail
// Run: zig build test -Dfile=ru-evnt-body-test.zig
// ===================================================================
const std = @import("std"); const ebod = @import("ru-evnt-body.zig");
test "id is kind:sku:version and the body is exact JSON without the note" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const evz = try ebod.evntMake(ar.allocator(), ebod.PUSH, .{ .skuz = "cars_a", .shop = "tkvn", .titl = "Vios", .pric = 450000000, .stoc = 1, .note = "private note", .stat = "live", .vers = 3 }, 1796000000000); try std.testing.expectEqualStrings("tkps.prod.push:cars_a:3", evz.idkz); try std.testing.expectEqualStrings("{\"idkz\":\"tkps.prod.push:cars_a:3\",\"kind\":\"tkps.prod.push\",\"skuz\":\"cars_a\",\"shop\":\"tkvn\",\"titl\":\"Vios\",\"pric\":450000000,\"stoc\":1,\"stat\":\"live\",\"vers\":3,\"timz\":1796000000000}", evz.body); try std.testing.expect(std.mem.indexOf(u8, evz.body, "private") == null); const two = try ebod.evntMake(ar.allocator(), ebod.HIDE, .{ .skuz = "cars_a", .stat = "hide", .vers = 4 }, 1); try std.testing.expectEqualStrings("tkps.prod.hide:cars_a:4", two.idkz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
