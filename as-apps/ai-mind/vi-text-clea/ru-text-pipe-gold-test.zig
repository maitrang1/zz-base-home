// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Golden tests: car-trade posts in real wording must clean to the exact expected text (the cars word list included)
// Flo: made-up posts built from reviewed real patterns > cleaRun with built-in + cars words > exact text compare
// I/O: none (pure; arena allocator)
// Run: zig build test -Dfile=ru-text-pipe-gold-test.zig
// ===================================================================
const std = @import("std"); const pipe = @import("ru-text-pipe.zig"); const cfgz = @import("cf-conf-load.zig"); const dicz = @import("st-teen-dict.zig");
const CARS = "{\"sx\":\"sản xuất\",\"tr\":\"triệu\",\"kh\":\"khách\",\"hn\":\"Hà Nội\",\"ls\":\"lịch sử\",\"bd\":\"bảo dưỡng\",\"bhtv\":\"bảo hiểm thân vỏ\",\"ppf\":\"PPF\",\"crv\":\"CRV\"}";
fn gold(input: []const u8, want: []const u8) !void { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); const dict = try dicz.dictMake(allo, &.{}, CARS, 100); const got = try pipe.cleaRun(allo, .{}, &dict, input); try std.testing.expectEqualStrings(want, got.text); }
test "gold: sedan post with trailing spaces, ls and tr" { try gold("Toyota Camry 2.0Q 2021  \nOdo: 7 vạn km -> full ls\nChào: 830 tr, Thu: 815 tr", "Toyota Camry 2.0Q 2021\nOdo: 7 vạn km -> full lịch sử\nChào: 830 triệu, Thu: 815 triệu"); }
test "gold: glued price units stay, ae becomes anh em, private code stays" { try gold("Giá 2tỷ 250tr thu linh động ae có khách báo lại", "Giá 2tỷ 250tr thu linh động anh em có khách báo lại"); try gold("Thu 635 kb", "Thu 635 kb"); try gold("Chào: 635tr / Thu: 625tr", "Chào: 635tr / Thu: 625tr"); }
test "gold: bd, bhtv, hn, xeee, case follows the source word" { try gold("Lăn bánh 2v1 km full bd hãng, xe còn bhtv", "Lăn bánh 2v1 km full bảo dưỡng hãng, xe còn bảo hiểm thân vỏ"); try gold("Bỉm Hn 1 chủ, cả xeee", "Bỉm Hà Nội 1 chủ, cả xe"); try gold("Sx 2019 đki 2020", "Sản xuất 2019 đki 2020"); try gold("SX 2019", "SẢN XUẤT 2019"); try gold("sx2023 siêu lướt", "sx2023 siêu lướt"); }
test "gold: PPF and CRV are fixed to the usual spelling, in any case" { try gold("dán full ppf sơn zin", "dán full PPF sơn zin"); try gold("Honda crv G", "Honda CRV G"); try gold("Honda Crv G, CRV L", "Honda CRV G, CRV L"); }
test "gold: one-letter k stays after a number, becomes không elsewhere; chat shorthand" { try gold("giá 350 k", "giá 350 k"); try gold("xe k lỗi", "xe không lỗi"); try gold("ko dc, vs mn", "không được, với mọi người"); try gold("trc khi mua, lh mình", "trước khi mua, liên hệ mình"); }
test "gold: broken encodings, stretched letters and marks" { try gold("Ä‘Æ°á»£c", "được"); try gold("đẹppppp!!!!!!", "đẹp!!!"); try gold("Vie\u{323}\u{302}t Nam\u{a0}\u{a0}xe", "Việt Nam xe"); }
test "gold: links are not touched, the words after them are; trong stays trong" { try gold("xem https://x.com/ls?tr=1 ls", "xem https://x.com/ls?tr=1 lịch sử"); try gold("trong xe còn ls đầy đủ", "trong xe còn lịch sử đầy đủ"); }
test "gold: a truck post" { try gold("Xe tải 1,9 tấn thùng kín sx 2022 giá 380tr, thu 360tr", "Xe tải 1,9 tấn thùng kín sản xuất 2022 giá 380tr, thu 360tr"); }
test "gold: a clean post is unchanged" { try gold("Mazda CX5 2.5AT 2019 Odo: 2 vạn km -> full lịch sử hãng", "Mazda CX5 2.5AT 2019 Odo: 2 vạn km -> full lịch sử hãng"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
