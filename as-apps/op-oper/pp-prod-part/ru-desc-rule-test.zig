// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests of the sale-text rules: tail split, layout, answer parse, number / link checks, fingerprint
// Flo: fixed strings > rule fns > asserts
// I/O: none
// Run: zig build test -Dfile=ru-desc-rule-test.zig
// ===================================================================
const std = @import("std"); const rule = @import("ru-desc-rule.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing; const eq = tt.expectEqualStrings;
const TITL = "Kia Morning 2020 Odo3.5V 600Triệu"; const BODY = "Kia Morning, đời 2020. Đã chạy 35.000 km. 1 chủ.";
const CAPT = BODY ++ "\n\nSale: 600 triệu - Zalo: 0900 - Code: cars_AAAA_AAAA.";
fn why(ar: std.mem.Allocator, title: []const u8, desc: []const u8) !?[]const u8 { return rule.check(ar, .{}, TITL, BODY, .{ .title = title, .desc = desc }); }
test "split and layout: contact swapped, price and code kept" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const got = (try rule.split(aa, CAPT, "cars_AAAA_AAAA")).?; try eq(BODY, got.body); try eq("Sale: 600 triệu", got.pric); try tt.expect(try rule.split(aa, CAPT, "cars_BBBB_BBBB") == null); try tt.expect(try rule.split(aa, "one line - Code: cars_AAAA_AAAA.", "cars_AAAA_AAAA") == null);
const text = try rule.layout(aa, .{ .contact = "Zalo: 0911", .opening = "Chào!" }, got.body, got.pric, "cars_AAAA_AAAA"); try eq("Chào!\n\n" ++ BODY ++ "\n\nSale: 600 triệu - Zalo: 0911 - Code: cars_AAAA_AAAA.", text); }
test "split reads the price from any contact line that holds the code" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); for ([_][2][]const u8{ .{ "Xe mã cars_A giá 1.265 tỷ. Liên hệ Gọi/Zalo: 0900_000_000.", "Sale: 1.265 tỷ" }, .{ "LH Zalo/Call: 0900 | 600 triệu | cars_A", "Sale: 600 triệu" }, .{ "Giá Liên hệ, mã cars_A, Call/Zalo: 0900", "Sale: Liên hệ" }, .{ "Code: cars_A - Sale: 585 triệu - Zalo: 0900", "Sale: 585 triệu" } }) |one| { const got = (try rule.split(aa, try std.mem.concat(aa, u8, &.{ BODY, "\n\n", one[0] }), "cars_A")).?; try eq(BODY, got.body); try eq(one[1], got.pric); } try tt.expect(try rule.split(aa, "A.\n\nXe cars_A, Zalo: 0900", "cars_A") == null); }
test "layout: blan=false drops blank lines, cont=false drops the last line" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const got = try rule.layout(aa, .{ .blan = false, .cont = false, .opening = "Chào!", .closing = "Cảm ơn" }, "A.\r\n \r\n\nB.", "Sale: 600 triệu", "cars_AAAA_AAAA"); try eq("Chào!\nA.\nB.\nCảm ơn", got);
try eq("A.\nSale: 1 - Zalo: 0911 - Code: cars_AAAA_AAAA.", try rule.layout(aa, .{ .blan = false, .contact = "Zalo: 0911" }, "A.", "Sale: 1", "cars_AAAA_AAAA")); try eq("A.\n\nB.", try rule.layout(aa, .{ .cont = false }, "A.\n\nB.", "Sale: 1", "cars_AAAA_AAAA")); }
test "parse takes the JSON block out of chatter" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const got = rule.parse(aa, "ok:\n```json\n{\"title\":\" A \",\"desc\":\"B\"}\n```").?; try eq("A", got.title); try eq("B", got.desc); try tt.expect(rule.parse(aa, "no json") == null); try tt.expect(rule.parse(aa, "{\"title\":\"A\"}") == null); }
test "check: numbers kept, none added, no new link" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const desc = "Xe Kia Morning đời 2020, mới đi 35.000 km, 1 chủ.";
try tt.expect((try why(aa, "Kia Morning 2020 - 600Triệu, Odo3.5V", desc)) == null);
try eq("a number not in the source", (try why(aa, TITL, desc ++ " Gọi 0987654321.")).?);
try eq("title lost a number", (try why(aa, "Kia Morning 2020", desc ++ " 600 3.5")).?);
try eq("lost a number", (try why(aa, TITL, "Xe đẹp, 1 chủ, đời 2020.")).?);
try eq("added a link", (try why(aa, TITL, desc ++ " www.x.vn")).?);
try eq("empty", (try why(aa, "", desc)).?); }
test "prompt: own instruction replaces the built-in one; fixed rules stay" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const has = std.mem.indexOf; const std1 = try rule.prompt(aa, .{}, "T", "B", 90); try tt.expect(has(u8, std1, "for a sales post") != null and has(u8, std1, "at most 90") != null); const own = try rule.prompt(aa, .{ .prompt = &.{ "Line one.", "Line two." } }, "T", "B", 90); try tt.expect(has(u8, own, "Line one.\nLine two.\nTone:") != null and has(u8, own, "for a sales post") == null); try tt.expect(has(u8, own, "Fixed rules: keep every number") != null and has(u8, own, "TITLE: T") != null); }
test "fingerprint follows source, settings and the AI switch" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const one = try rule.hashOf(aa, .{ .contact = "a" }, "t", "c"); try eq(one, try rule.hashOf(aa, .{ .contact = "a" }, "t", "c")); for ([_]cfgz.Desc{ .{ .contact = "b" }, .{ .contact = "a", .tone = "x" }, .{ .contact = "a", .ai_on = true }, .{ .contact = "a", .prompt = &.{"p"} }, .{ .contact = "a", .blan = false }, .{ .contact = "a", .cont = false } }) |two| try tt.expect(!std.mem.eql(u8, one, try rule.hashOf(aa, two, "t", "c"))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
