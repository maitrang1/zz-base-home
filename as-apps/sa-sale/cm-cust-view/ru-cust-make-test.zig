// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the customer view builder: phone keys (field and text), mask, Vietnamese name fold, links by phone then by unique name, one sender links once, order
// Flo: fixed partners, senders, texts > phonKey / phonKeys / phonMask / nameFold / custMake > expected rows
// I/O: none (pure)
// Run: zig build test -Dfile=ru-cust-make-test.zig
// ===================================================================
const std = @import("std"); const mk = @import("ru-cust-make.zig"); const dr = @import("st-dire-read.zig"); const mr = @import("st-mess-read.zig"); const tt = std.testing; const eq = tt.expectEqual; const es = tt.expectEqualStrings;
test "phone keys: field digits, text runs of 9-12 digits with single separators, last 9; masks" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try es("912345678", (try mk.phonKey(aa, "+84 912 345 678")).?); try eq(@as(?[]const u8, null), try mk.phonKey(aa, "12345678")); const keys = try mk.phonKeys(aa, "lh 0912.345.678 hoac 0987654321, gia 650 trieu, 2020, ma 1234567890123");
try eq(@as(usize, 2), keys.len); try es("912345678", keys[0]); try es("987654321", keys[1]); try eq(@as(usize, 0), (try mk.phonKeys(aa, "0912  345678 x")).len); try es("+84…678", try mk.phonMask(aa, "+84912345678")); try es("", try mk.phonMask(aa, "123")); }
test "nameFold: Vietnamese upper to lower, spaces collapsed" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try es("cù thuận an", try mk.nameFold(aa, "  CÙ   THUẬN An ")); try es("đỗ ơn ưng", try mk.nameFold(aa, "ĐỖ ƠN ƯNG")); try es("", try mk.nameFold(aa, "   ")); }
fn snd(from: []const u8, name: []const u8, msgz: i64) mr.Send { return .{ .acct = "a1", .from = from, .name = name, .msgz = msgz, .text = 1, .phot = 0, .thre = 1, .dmzz = 0, .frst = 1, .last = 2 }; }
test "custMake: phone link first, then unique name, never a twice-used sender or a shared name; order both, part, zalo by messages" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator();
const parts = [_]dr.Part{ .{ .pubi = "pa_one", .name = "Ann Lee", .phon = "+84912345678", .stat = "active" }, .{ .pubi = "pa_two", .name = "Bình Trần", .phon = "", .stat = "pending" }, .{ .pubi = "pa_three", .name = "Twin", .phon = "+84900000001", .stat = "active" }, .{ .pubi = "pa_four", .name = "Ánh", .phon = "+84987654321", .stat = "active" } };
const sends = [_]mr.Send{ snd("s1", "Seller X", 50), snd("s2", "BÌNH TRẦN", 9), snd("s3", "Twin", 3), snd("s4", "Twin", 2), snd("s5", "Ánh", 90) }; const texts = [_]mr.Text{ .{ .acct = "a1", .from = "s1", .text = "xe dep lh 0912 345 678" }, .{ .acct = "a1", .from = "s5", .text = "goi 0912345678" } };
const rows = try mk.custMake(aa, &parts, &sends, &texts); try eq(@as(usize, 6), rows.len); try es("both", rows[0].kind); try es("pa_four", rows[0].iden); try es("name", rows[0].link); try es("s5", rows[0].zalo_from); try eq(@as(i64, 90), rows[0].msgz);
try es("pa_one", rows[1].iden); try es("phon", rows[1].link); try es("s1", rows[1].zalo_from); try es("+84…678", rows[1].phon_mask); try es("pa_two", rows[2].iden); try es("name", rows[2].link); try es("s2", rows[2].zalo_from);
try es("part", rows[3].kind); try es("pa_three", rows[3].iden); try es("", rows[3].link); try es("zalo", rows[4].kind); try es("za-a1-s3", rows[4].iden); try es("za-a1-s4", rows[5].iden); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
