// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the seller's pitch: private clauses never pass, shown facts are not repeated
// Flo: sample posts > pitch text
// I/O: memory only
// Run: zig build test -Dfile=ru-copy-pitc-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pitc = @import("ru-copy-pitc.zig"); const tt = std.testing;
const DROP: []const []const u8 = &.{ "địa chỉ", "thu", "chào", "anh em", "kb", "zalo", "xem xe" };
fn run(aa: std.mem.Allocator, drop: []const []const u8, text: []const u8) ![]const u8 { var vals: [cfgz.SLOT.len][]const u8 = @splat(""); for (cfgz.SLOT, 0..) |name, indx| { if (std.mem.eql(u8, name, "good")) vals[indx] = "xe đẹp"; } return pitc.pitchOf(aa, drop, &.{ "xe đẹp", "hậu led" }, &.{&.{ "good", "xe đẹp", "xe đẹp" }}, &vals, text); }
test "pitch: seller clauses stay word for word, the first letter goes up" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("Gầm cao linh hoạt, tiện nghi, Thua xe mới có mỗi cái thùng", try run(aa, DROP, "✅ gầm cao linh hoạt, tiện nghi... Thua xe mới có mỗi cái thùng!")); }
test "pitch: phones, prices, plates, addresses, dealer talk, headings and shown facts are dropped" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); for ([_][]const u8{ "LH 0912 345 678", "Giá thu 565", "xưa mua tỷ 7 nay còn 600", "Bks : 17A-455.44", "địa chỉ nguyễn chánh Hà Nội", "anh em khách báo lại", "Thu tiền mặt kb", "Zalo em nhé", "@All", "Trang bị :", "xe đẹp", "Xem Xe Cầu Giấy" }) |one| try tt.expectEqualStrings("", try run(aa, DROP, one)); }
test "pitch: the rest of a no-list never stands alone; a clause naming the car is a heading" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("Cam kết xe không đâm đụng", try run(aa, DROP, "cam kết xe không đâm đụng, ngập nước, thủy kích")); try tt.expectEqualStrings("Không gian rộng, tiện nghi", try run(aa, DROP, "không gian rộng, tiện nghi")); var vals: [cfgz.SLOT.len][]const u8 = @splat(""); vals[0] = "Honda"; try tt.expectEqualStrings("", try pitc.pitchOf(aa, DROP, &.{}, &.{}, &vals, "Honda City RS")); }
test "pitch: a phrase the caption already states is cut out, one it does not state stays" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("Cam kết chất lượng, hậu Led", try run(aa, DROP, "xe đẹp cam kết chất lượng, Xe Đẹp cam kết chất lượng, hậu Led")); }
test "pitch: no drop list = no pitch at all" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("", try run(aa, &.{}, "gầm cao linh hoạt")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
