// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for trim + engine reading, sheet matching and the public price
// Flo: real-shaped captions > read / pick / publ
// I/O: in-memory only
// Run: zig build test -Dfile=ru-trim-read-test.zig
// ===================================================================
const std = @import("std"); const tr = @import("ru-trim-read.zig"); const sp = @import("ru-sheet-pick.zig"); const bc = @import("ru-band-calc.zig"); const tt = std.testing; const eqs = tt.expectEqualStrings;
const MZDA = [_][]const u8{ "Premium Exclusive", "Premium Sport|pre sport", "Premium", "Signature", "Sport" };
const Case = struct { text: []const u8, bran: []const u8, modl: []const u8, year: i64, list: []const []const u8, trim: []const u8, engn: []const u8 };
test "trim and engine come from the car's title line only; unproven stays empty" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator();
const cases = [_]Case{
.{ .text = "Mazda Cx5 2.5AT 2WD Signature-2021 Xe một chủ", .bran = "mazda", .modl = "cx5", .year = 2021, .list = &MZDA, .trim = "Signature", .engn = "2.5" },
.{ .text = "Everest Titanium 1 cầu 2024\nLăn bánh 2v1 km full", .bran = "ford", .modl = "everest", .year = 2024, .list = &.{ "Titanium Plus", "Titanium" }, .trim = "Titanium", .engn = "" },
.{ .text = "Kia Carnival 2.2D Signature 2023", .bran = "kia", .modl = "carnival", .year = 2023, .list = &.{ "Signature", "Premium" }, .trim = "Signature", .engn = "2.2" },
.{ .text = "Mazda CX5 2020 chạy zin 1.8v km", .bran = "mazda", .modl = "cx5", .year = 2020, .list = &MZDA, .trim = "", .engn = "" },
.{ .text = "Toyota Corolla Cross 1.8V 2025", .bran = "toyota", .modl = "corollacross", .year = 2025, .list = &.{ "V", "G" }, .trim = "V", .engn = "1.8" },
.{ .text = "🚘 Honda CRV Bản L Cao Cấp. Sản xuất Cuối 2024", .bran = "honda", .modl = "crv", .year = 2024, .list = &.{ "L|crvl", "G|crvg", "E" }, .trim = "L", .engn = "" },
.{ .text = "Mới về tối qua\ncx5 sản xuất 2023 premium\nchạy 3v6 km", .bran = "mazda", .modl = "cx5", .year = 2023, .list = &MZDA, .trim = "Premium", .engn = "" },
.{ .text = "Mazda CX-5 2.0 Pre Sport 2024", .bran = "mazda", .modl = "cx5", .year = 2024, .list = &MZDA, .trim = "Premium Sport", .engn = "2.0" },
.{ .text = "Mazda CX5 2022 bản Premium hay Signature đều có", .bran = "mazda", .modl = "cx5", .year = 2022, .list = &MZDA, .trim = "", .engn = "" },
.{ .text = "Mazda CX5 2022\nGiá 1.5tr\nodo 2.5 vạn", .bran = "mazda", .modl = "cx5", .year = 2022, .list = &MZDA, .trim = "", .engn = "" } };
for (cases) |one| { const got = try tr.read(aa, &.{one.text}, one.bran, one.modl, one.year, one.list); eqs(one.trim, got.trim) catch |err3| { std.debug.print("trim: {s}\n", .{one.text}); return err3; }; eqs(one.engn, got.engn) catch |err3| { std.debug.print("engine: {s}\n", .{one.text}); return err3; }; }
const two = try tr.read(aa, &.{ "Mazda CX5 2.0 Premium", "Mazda CX5 2.5AT Premium" }, "mazda", "cx5", 2022, &MZDA); try eqs("Premium", two.trim); try eqs("", two.engn); }
test "sheet pick: one sheet of the same car and trim, engine not in conflict; else none" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator();
const shet = [_]@import("st-srcz-read.zig").Sheet{ .{ .spec = "mazda|cx5|base|2021", .sorc = "b", .engn = "" }, .{ .spec = "mazda|cx5|25signature|2021", .sorc = "s", .engn = "2488" }, .{ .spec = "mazda|cx5|20premium|2021", .sorc = "p", .engn = "" }, .{ .spec = "mazda|cx5|25premium|2021", .sorc = "q", .engn = "" }, .{ .spec = "ford|everest|titanium4x2|2023", .sorc = "e", .engn = "1996" } };
const key = sp.keyOf("mazda|cx5|base|2021").?; try eqs("s", (try sp.pick(aa, &shet, key, "Signature", "2.5", "")).?.sorc); try tt.expect(try sp.pick(aa, &shet, key, "Signature", "2.0", "") == null); try tt.expect(try sp.pick(aa, &shet, key, "Premium", "", "") == null); try eqs("p", (try sp.pick(aa, &shet, key, "Premium", "2.0", "")).?.sorc); try tt.expect(try sp.pick(aa, &shet, key, "", "2.5", "") == null);
try eqs("e", (try sp.pick(aa, &shet, sp.keyOf("ford|everest|base|2023").?, "Titanium", "2.0", "")).?.sorc); try tt.expect(try sp.pick(aa, &shet, sp.keyOf("ford|everest|base|2023").?, "Titanium", "2.0", "4") == null); const four = try tr.read(aa, &.{"Ford Everest Titanium 2.0L 4x4 2023"}, "ford", "everest", 2023, &.{"Titanium"}); try eqs("4", four.driv); const glue = try tr.read(aa, &.{"MAZDA CX-8 AWD 2.5SIGNATURE 2025"}, "mazda", "cx8", 2025, &.{"Signature"}); try eqs("Signature", glue.trim); try eqs("2.5", glue.engn); try eqs("platinum", sp.nameOf("platinum204x2").name); try tt.expectEqual(@as(u32, 20), sp.nameOf("platinum204x2").tenz); }
test "public price: own price wins; else the seller's price x 102% rounded up to a million; 0 = off or none" { try tt.expectEqual(@as(i64, 2_479_000_000), bc.publ(0, 2_430_000_000, 102)); try tt.expectEqual(@as(i64, 2_450_000_000), bc.publ(2_450_000_000, 2_430_000_000, 102)); try tt.expectEqual(@as(i64, 510_000_000), bc.publ(0, 500_000_000, 102)); try tt.expectEqual(@as(i64, 0), bc.publ(0, 2_430_000_000, 0)); try tt.expectEqual(@as(i64, 0), bc.publ(0, 0, 102)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
