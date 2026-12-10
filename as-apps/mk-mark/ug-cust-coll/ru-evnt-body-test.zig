// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-evnt-body.zig
// Flo: one exact body; the id is kind:rcod; the note never leaks
// I/O: none
// Run: zig build test -Dfile=ru-evnt-body-test.zig
// ===================================================================
const std = @import("std"); const ebod = @import("ru-evnt-body.zig"); const type3 = @import("st-ugcc-type.zig");
const REQ: type3.Req = .{ .rcod = "ug7", .cont = "pn:1", .chan = "zalo", .akin = "photo", .camp = "tet", .note = "private note", .stat = "appr", .scop = "web", .proof = "cn:55", .path = "a/b.jpg", .hash = "ab", .expr = 2000 };
test "id is kind:rcod and the body is exact JSON without the note" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const evz = try ebod.evntMake(ar.allocator(), ebod.USEOK, REQ, 1796000000000); try std.testing.expectEqualStrings("ugcc.use.ok:ug7", evz.idkz); try std.testing.expectEqualStrings("{\"idkz\":\"ugcc.use.ok:ug7\",\"kind\":\"ugcc.use.ok\",\"rcod\":\"ug7\",\"cont\":\"pn:1\",\"chan\":\"zalo\",\"akin\":\"photo\",\"camp\":\"tet\",\"stat\":\"appr\",\"scop\":\"web\",\"proof\":\"cn:55\",\"path\":\"a/b.jpg\",\"hash\":\"ab\",\"expr\":2000,\"timz\":1796000000000}", evz.body); try std.testing.expect(std.mem.indexOf(u8, evz.body, "private") == null); const two = try ebod.evntMake(ar.allocator(), ebod.STOPZ, REQ, 1); try std.testing.expectEqualStrings("ugcc.use.stop:ug7", two.idkz); const tri = try ebod.evntMake(ar.allocator(), ebod.ASK, REQ, 1); try std.testing.expectEqualStrings("ugcc.ask.send:ug7", tri.idkz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
