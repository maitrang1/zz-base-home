// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-brie-rend: slots, default template, unknown and open slots, plain text kept
// Flo: render text > assert output or BadTmpl
// I/O: none (pure, arena)
// Run: zig build test -Dfile=ru-brie-rend-test.zig
// ===================================================================
const std = @import("std"); const rend = @import("ru-brie-rend.zig"); const type3 = @import("st-brie-type.zig");
const BRI: type3.Brie = .{ .plat = "tiktok", .hand = "ann", .camp = "tet26", .kind = "amba", .star = 19782, .endd = 19800, .fee = 3000000, .dlvr = 2, .post = "1 reel", .note = "" };
test "every slot is filled; spaces inside braces are ignored" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const out = try rend.render(aa, "{{plat}}|{{ hand }}|{{camp}}|{{kind}}|{{star}}|{{end}}|{{fee}}|{{dlvr}}|{{post}}|{{note}}", BRI); try std.testing.expectEqualStrings("tiktok|ann|tet26|ambassador|2024-02-29|2024-03-18|3000000|2|1 reel|none", out); }
test "open-ended and missing values read as words" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); var bri = BRI; bri.endd = 0; bri.post = ""; bri.star = 0; const out = try rend.render(aa, "{{star}}|{{end}}|{{post}}", bri); try std.testing.expectEqualStrings("not set|open-ended|see campaign plan", out); }
test "unknown slot, open slot and a lone brace" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectError(error.BadTmpl, rend.render(aa, "x {{bogus}} y", BRI)); try std.testing.expectError(error.BadTmpl, rend.render(aa, "x {{plat", BRI)); try std.testing.expectEqualStrings("a { b } c", try rend.render(aa, "a { b } c", BRI)); try std.testing.expectEqualStrings("", try rend.render(aa, "", BRI)); }
test "the default template renders, keeps the ad-label rule and leaves no slot behind" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const out = try rend.render(aa, rend.DFLT, BRI); try std.testing.expect(std.mem.indexOf(u8, out, "{{") == null); try std.testing.expect(std.mem.indexOf(u8, out, "#ad") != null); try std.testing.expect(std.mem.indexOf(u8, out, "Campaign: tet26 (ambassador)") != null); try std.testing.expect(std.mem.indexOf(u8, out, "Fee: 3000000 VND") != null); for (out) |chrz| { try std.testing.expect(chrz < 128); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
