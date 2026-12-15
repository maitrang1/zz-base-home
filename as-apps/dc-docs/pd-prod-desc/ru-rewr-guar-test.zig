// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the AI copy guard: each refusal reason
// Flo: one good answer passes > one bad answer per reason
// I/O: none
// Run: zig build test -Dfile=ru-rewr-guar-test.zig
// ===================================================================
const std = @import("std"); const guar = @import("ru-rewr-guar.zig"); const cfgz = @import("cf-conf-load.zig"); const tt = std.testing;
const WANT: guar.Want = .{ .titl = "Mazda CX-5 2018 Odo5.0V 725Triệu", .body = "Đã chạy 50.000 km. Máy 2.0L.", .year = "2018", .price = "725Triệu", .titl_maxz = 60, .body_maxz = 200 };
fn why(aa: std.mem.Allocator, titl: []const u8, body: []const u8) ![]const u8 { const nich: cfgz.Nich = .{ .clai_drop = &.{"tốt nhất"}, .info_priv = &.{"list_link"} }; return (try guar.guard(aa, nich, WANT, titl, body)) orelse "ok"; }
test "numbers keep their value across dots" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const got = try guar.nums(ar.allocator(), "70.000 km, 2,0L."); try tt.expectEqual(@as(usize, 2), got.len); try tt.expectEqualStrings("70000", got[0]); try tt.expectEqualStrings("20", got[1]); }
test "a good rewrite passes; each broken one is named" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const titl = "Mazda CX-5 2018, giá 725 Triệu"; const body = "Xe mới lăn bánh 50.000 km, máy 2.0L.";
try tt.expectEqualStrings("ok", try why(aa, titl, body)); try tt.expectEqualStrings("line", try why(aa, "a\nb", body)); try tt.expectEqualStrings("empty", try why(aa, titl, "")); try tt.expectEqualStrings("long", try why(aa, &@as([61]u8, @splat('x')), body)); try tt.expectEqualStrings("phon", try why(aa, titl, "Gọi 0912 345 678")); try tt.expectEqualStrings("link", try why(aa, titl, "Xem www.abc")); try tt.expectEqualStrings("numb", try why(aa, titl, "Chạy 30.000 km"));
try tt.expectEqualStrings("fact", try why(aa, "Mazda CX-5 giá 725 Triệu", body)); try tt.expectEqualStrings("fact", try why(aa, "Mazda CX-5 2018", body)); try tt.expectEqualStrings("clai", try why(aa, titl, "Xe tốt nhất chợ")); try tt.expectEqualStrings("dupl", try why(aa, titl, titl)); }
test "a title names only this car's gearbox and fuel" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const src = "Mazda CX-5 2018 CVT xăng 2.0L";
for ([_][]const u8{ "CX-5 CVT Xăng", "CX-5 Số Tự Động 2.0L", "CX-5 SốTựĐộng vô cấp", "Platinum 2.0L" }) |okay| try tt.expectEqual(@as(?[]const u8, null), try guar.wordBad(aa, src, okay));
for ([_][]const u8{ "CX-5 AT", "CX-5 2.0AT", "CX-5 SốSàn", "CX-5 DCT" }) |bad| try tt.expectEqualStrings("gear", (try guar.wordBad(aa, src, bad)).?);
for ([_][]const u8{ "CX-5 Dầu2.0L", "CX-5 MáyDầu", "CX-5 Diesel", "CX-5 Điện", "CX-5 Hybrid" }) |bad| try tt.expectEqualStrings("fuel", (try guar.wordBad(aa, src, bad)).?);
try tt.expectEqual(@as(?[]const u8, null), try guar.wordBad(aa, "Everest AT dầu", "Everest SốAT Diesel")); try tt.expectEqualStrings("fuel", (try guar.wordBad(aa, "Tucson 2021", "Tucson Xăng")).?); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
