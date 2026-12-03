// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-evnt-body: stable id, exact JSON body
// Flo: fixed creator and score > build event > assert id and JSON text
// I/O: in-memory values (tests) > pass or fail
// Run: zig build test -Dfile=ru-evnt-body-test.zig
// ===================================================================
const std = @import("std"); const ebod = @import("ru-evnt-body.zig"); const type3 = @import("st-find-type.zig");
test "event id is kind:plat:hand:brief and the body carries the facts" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const cnd: type3.Cand = .{ .plat = "tiktok", .hand = "ngoc", .name = "Ngọc \"R\"", .foll = 5000, .link = "https://t.example/ngoc" }; const res: type3.Sres = .{ .tier = "nano", .nich = 100, .regi = 100, .enga = 37, .tota = 81 }; const got = try ebod.evntMake(aa, ebod.KSHO, cnd, "b1", res, 1796000000000); try std.testing.expectEqualStrings("kocz.shor:tiktok:ngoc:b1", got.idkz); try std.testing.expectEqualStrings("{\"idkz\":\"kocz.shor:tiktok:ngoc:b1\",\"kind\":\"kocz.shor\",\"plat\":\"tiktok\",\"hand\":\"ngoc\",\"name\":\"Ngọc \\\"R\\\"\",\"foll\":5000,\"tier\":\"nano\",\"brie\":\"b1\",\"tota\":81,\"nich\":100,\"regi\":100,\"enga\":37,\"link\":\"https://t.example/ngoc\",\"timz\":1796000000000}", got.body); }
test "body is valid JSON and the id inside equals the id outside; drop has its own id" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const cnd: type3.Cand = .{ .plat = "facebook", .hand = "a.b" }; const got = try ebod.evntMake(aa, ebod.KDRP, cnd, "b2", .{}, 5); const valu = try std.json.parseFromSliceLeaky(std.json.Value, aa, got.body, .{}); try std.testing.expectEqualStrings(got.idkz, valu.object.get("idkz").?.string); try std.testing.expectEqualStrings("kocz.drop:facebook:a.b:b2", got.idkz); try std.testing.expectEqualStrings("kocz.drop", valu.object.get("kind").?.string); const shr = try ebod.evntMake(aa, ebod.KSHO, cnd, "b2", .{}, 5); try std.testing.expect(!std.mem.eql(u8, shr.idkz, got.idkz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
