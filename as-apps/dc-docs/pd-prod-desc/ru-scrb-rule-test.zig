// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the scrb rules: contact and address lines, the seller name, phones (spaced, dotted, dashed, +84), links, plates, a long digit run; a car's plate city stays
// Flo: fake seller text (fake names and numbers only) > scrub > assert the text and held()
// I/O: pure; no disk
// Run: zig build test -Dfile=ru-scrb-rule-test.zig
// ===================================================================
const std = @import("std"); const rule = @import("ru-scrb-rule.zig"); const tt = std.testing;
fn run(name: []const u8, text: []const u8) ![]const u8 { return rule.scrub(tt.allocator, name, text); }
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
test "contact and address lines are dropped whole; the car lines stay" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const outp = try rule.scrub(ar.allocator(), "", "Mazda CX-5 2018\nLH: 0912 345 678\nĐ/c: 12 ngõ 5 Cầu Giấy\nĐịa chỉ kho xe\nZalo 0912345678\nGiá 725 triệu\nHotline gấp\nXe biển HÀ NỘI chủ đi giữ gìn"); try tt.expectEqualStrings("Mazda CX-5 2018\nGiá 725 triệu\nXe biển HÀ NỘI chủ đi giữ gìn", outp); }
test "the seller's own name goes in any case, spaces close; a short name is left alone" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("Xe đẹp nhận lại xe", try rule.scrub(aa, "Hung Auto", "Xe đẹp HUNG auto nhận lại xe")); try tt.expectEqualStrings("Xe đẹp A nhận", try rule.scrub(aa, "A", "Xe đẹp A nhận")); try tt.expectEqualStrings("Xe đẹp", try rule.scrub(aa, "Hùng Auto", "Xe hùng auto đẹp")); }
test "phones in every shape, links, plates and chassis numbers are cut" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); for ([_][]const u8{ "xe 0912.345.678 đẹp", "xe 0912-345-678 đẹp", "xe 0912 345 678 đẹp", "xe 0912_345_678 đẹp", "xe +84912345678 đẹp", "xe 0912345678 đẹp" }) |one| { const outp = try rule.scrub(aa, "", one); try tt.expectEqualStrings("xe đẹp", outp); } try tt.expectEqualStrings("xe đẹp", try rule.scrub(aa, "", "xe https://fb.com/abc đẹp")); try tt.expectEqualStrings("xe đẹp", try rule.scrub(aa, "", "xe 30A-123.45 đẹp")); try tt.expectEqualStrings("xe đẹp", try rule.scrub(aa, "", "xe RLHPC4202NY123456 đẹp")); }
test "a phone with no 0 up front survives the shapes and held() catches it; prices and km do not" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const outp = try rule.scrub(ar.allocator(), "", "Xe chính chủ 84912345678 đẹp"); try tt.expect(has(outp, "84912345678")); try tt.expect(rule.held(outp)); try tt.expect(!rule.held("Giá 725.000.000 đ, đi 50.000 km, 7 chỗ")); try tt.expect(!rule.held("")); }
test "blank runs close to one, ends are trimmed, an all-contact text is empty" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("A\n\nB", try rule.scrub(aa, "", "\n\nA\n\n\n\nB\n\n")); try tt.expectEqualStrings("", try rule.scrub(aa, "", "Gọi 0987654321\nLH: 0987654321")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
