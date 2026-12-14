// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests of the raw clean-up: phone shapes, address, one line, AI cut list
// Flo: fake seller text > oneLine / aiCut > asserts
// I/O: strings only
// Run: zig build test -Dfile=ru-rawz-clea-test.zig
// ===================================================================
const std = @import("std"); const clea = @import("ru-rawz-clea.zig");
const tt = std.testing;
fn one(aa: std.mem.Allocator, text: []const u8) !clea.Line { return clea.oneLine(aa, &.{text}, ", "); }
test "phones of every shape go, with their label; prices, years and distances stay" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator();
for ([_][]const u8{ "0900000001", "0900 000 001", "0900.000.001", "0900-000-001", "+84 900 000 001", "84900000001", "o900000001", "không chín không không không không không không không một", "024 3000 0001" }) |num| { const got = try one(aa, try std.fmt.allocPrint(aa, "Xe đẹp\nLh: {s}", .{num})); try tt.expectEqualStrings("Xe đẹp", got.text); }
for ([_][]const u8{ "E34 2025 pin odo 4,5v giad thu 385 btc", "Lux 2022 đi 50000 km, Thu 490", "giá 1090000000 đ", "mã 09000000012345", "hai ba năm nữa" }) |keep| try tt.expectEqualStrings(keep, (try one(aa, keep)).text);
try tt.expectEqualStrings("Bán xe gọi nhé", (try one(aa, "Bán xe 0900000001 gọi nhé")).text); }
test "lines and messages become one line, blanks gone, address cut or flagged" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator();
const got = try clea.oneLine(aa, &.{ "Hàng mới\n\nXe đẹp.\n", "Thu 490\nĐịa chỉ: 1 Phố A" }, ", "); try tt.expectEqualStrings("Hàng mới, Xe đẹp, Thu 490", got.text); try tt.expect(!got.check);
try tt.expect((try one(aa, "Xe ở phường B")).check); try tt.expect((try one(aa, "Thu 770, xem xe quận C")).check and (try one(aa, "Ai xem xe alo")).check);
try tt.expectEqualStrings("Trang bị: cam, phim", (try one(aa, "Trang bị:\n-cam\n• phim")).text);
try tt.expectEqualStrings("Thu 490, Lh: 1", try clea.withTail(aa, "Thu 490", "Lh: 1", ", ")); }
test "the AI may only cut exact short pieces" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const line: clea.Line = .{ .text = "Xe đẹp nguyên bản, ở Cầu Giấy, Thu 490 nhé cả nhà" };
const cut = (try clea.aiCut(aa, line, "```json\n{\"cut\":[\"ở Cầu Giấy\"]}\n```", ", ")).?; try tt.expectEqualStrings("Xe đẹp nguyên bản, Thu 490 nhé cả nhà", cut.text); try tt.expect(!cut.check);
const odd = (try clea.aiCut(aa, line, "{\"cut\":[\"not there\"]}", ", ")).?; try tt.expectEqualStrings(line.text, odd.text); try tt.expect(odd.check);
const big = (try clea.aiCut(aa, line, try std.fmt.allocPrint(aa, "{{\"cut\":[\"{s}\"]}}", .{line.text}), ", ")).?; try tt.expectEqualStrings(line.text, big.text); try tt.expect(big.check);
try tt.expect((try clea.aiCut(aa, line, "sorry", ", ")) == null); }
test "phone marks go with their number" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const got = try clea.oneLine(ar.allocator(), &.{"Thu 250tr\n☎☎ 0912 345 678\n📞 0912345678"}, ", "); try tt.expectEqualStrings("Thu 250tr", got.text); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
