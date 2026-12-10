// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-scor-vali: platform, handle, numbers, bits, selector
// Flo: raw text > clean value or a typed error
// I/O: none (arena)
// Run: zig build test -Dfile=ru-scor-vali-test.zig
// ===================================================================
const std = @import("std"); const vali = @import("ru-scor-vali.zig"); const ml = @import("ru-scor-line.zig");
fn arenaz() std.heap.ArenaAllocator { return std.heap.ArenaAllocator.init(std.testing.allocator); }
test "plat is case-folded from the list; unknown is BadPlat" { try std.testing.expectEqualStrings("tiktok", try vali.platCano(.{}, " TikTok ")); try std.testing.expectError(error.BadPlat, vali.platCano(.{}, "myspace")); }
test "hand: drop @, lower, charset and length" { var ar = arenaz(); defer ar.deinit(); try std.testing.expectEqualStrings("shop.ngoc", try vali.handCano(ar.allocator(), "@Shop.Ngoc")); try std.testing.expectError(error.BadHand, vali.handCano(ar.allocator(), "a b")); try std.testing.expectError(error.BadHand, vali.handCano(ar.allocator(), "")); const longz = try @import("te-scor-fixt.zig").rept(ar.allocator(), 'a', 65); try std.testing.expectError(error.BadHand, vali.handCano(ar.allocator(), longz)); }
test "numbers: empty = -1, digits only, over the max refused" { try std.testing.expectEqual(@as(i64, -1), try vali.digiNum("", -1, 100)); try std.testing.expectEqual(@as(i64, 100), try vali.digiNum(" 100 ", -1, 100)); try std.testing.expectError(error.BadNumb, vali.digiNum("101", -1, 100)); try std.testing.expectError(error.BadNumb, vali.digiNum("-1", -1, 100)); try std.testing.expectError(error.BadNumb, vali.digiNum("1.5", -1, 100)); }
test "a full row is cleaned; uniq over 100 and bio 2 are refused" { var ar = arenaz(); defer ar.deinit(); const okay = try vali.fakeMake(ar.allocator(), .{}, .{ .plat = "tiktok", .hand = "@Ann", .foll = "1200", .uniq = "80", .bio = "1", .note = "a\tb" }); try std.testing.expectEqualStrings("ann", okay.hand); try std.testing.expectEqual(@as(i64, 1200), okay.fake.foll); try std.testing.expectEqual(@as(i64, -1), okay.fake.folg); try std.testing.expectEqualStrings("a b", okay.fake.note); try std.testing.expectError(error.BadNumb, vali.fakeMake(ar.allocator(), .{}, .{ .plat = "tiktok", .hand = "a", .uniq = "101" })); try std.testing.expectError(error.BadNumb, vali.fakeMake(ar.allocator(), .{}, .{ .plat = "tiktok", .hand = "a", .bio = "2" })); }
test "selector needs plat:hand" { var ar = arenaz(); defer ar.deinit(); const sel = try vali.seleParse(ar.allocator(), .{}, "tiktok:@Ann"); try std.testing.expectEqualStrings("ann", sel.hand); try std.testing.expectError(error.NotFound, vali.seleParse(ar.allocator(), .{}, "tiktok")); }
test "text: control chars refused, long refused" { var ar = arenaz(); defer ar.deinit(); try std.testing.expectError(error.BadText, vali.textCano(ar.allocator(), "a\x01b", 10)); try std.testing.expectError(error.BadText, vali.textCano(ar.allocator(), "abcdefghijkl", 10)); _ = ml.Fow{}; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN==============
