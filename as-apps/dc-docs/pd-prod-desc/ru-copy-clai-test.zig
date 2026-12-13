// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for clai_drop: claims leave, everything else stays, a product always has copy
// Flo: sample text > what is left
// I/O: memory only
// Run: zig build test -Dfile=ru-copy-clai-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const clai = @import("ru-copy-clai.zig"); const draf = @import("ru-copy-draf.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const tt = std.testing;
const LIST: []const []const u8 = &.{ "100%", "#1", "số 1", "chữa khỏi", "cure" };
test "clai: whole words only, any case" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); for ([_][]const u8{ "zin 100%", "✅100%✅", "SỐ 1 Sài Gòn", "xe #1!", "Chữa khỏi" }) |one| try tt.expect(try clai.hit(aa, LIST, one)); for ([_][]const u8{ "1100%", "100 triệu", "số 10", "#12", "secure", "phố 1" }) |one| try tt.expect(!try clai.hit(aa, LIST, one)); try tt.expect(!try clai.hit(aa, &.{}, "zin 100%")); }
test "clai: title loses the phrase, caption the line, pitch the clause" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("Kia Morning zin 2020", try clai.words(aa, LIST, "Kia Morning zin 100% 2020")); try tt.expectEqualStrings("Kia 2020", try clai.words(aa, LIST, "Kia số 1 2020")); try tt.expectEqualStrings("Kia\n2020\n\nSale: A", try clai.lines(aa, LIST, "Kia\nMáy zin 100%\n2020\n\nXe số 1\n\nSale: A")); try tt.expectEqualStrings("Gầm cao. Tiện nghi", try clai.items(aa, LIST, "Gầm cao. Máy zin 100%. Tiện nghi")); }
test "clai: a draft never comes out empty" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const nich: cfgz.Nich = .{ .clai_drop = LIST }; const fact: tmpl.Fact = .{ .priv = "p1", .publ = "C1", .stat = "redy", .text = "" }; const out = try draf.drafOf(aa, nich, .{ .titl = "cure", .capt = "cure" }, fact); try tt.expect(out.titl.len > 0); try tt.expect(out.capt.len > 0); try tt.expect(!try clai.hit(aa, LIST, out.titl)); try tt.expect(!try clai.hit(aa, LIST, out.capt)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
