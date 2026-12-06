// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the phone mask: phones go, prices and km stay
// Flo: hand-made texts > mask > compare with the expected text
// I/O: none (pure)
// Run: zig build test -Dfile=ru-revi-mask-test.zig
// ===================================================================
const std = @import("std"); const mk = @import("ru-revi-mask.zig"); const T = std.testing;
fn chk(src: []const u8, want: []const u8) !void { const got = try mk.maskRun(T.allocator, src); defer T.allocator.free(got); try T.expectEqualStrings(want, got); }
test "phones in plain, dotted, spaced and dashed form are hidden" { try chk("LH 0912345678 nhe", "LH [sdt] nhe"); try chk("LH 0912.345.678 nhe", "LH [sdt] nhe"); try chk("LH 0912 345 678.", "LH [sdt]."); try chk("sdt 091-234-5678", "sdt [sdt]"); try chk("0901 234 567", "[sdt]"); try chk("090 1234 567 va 0988.111.222", "[sdt] va [sdt]"); }
test "country code forms, with and without plus" { try chk("goi +84 912 345 678 ngay", "goi [sdt] ngay"); try chk("goi 84912345678 ngay", "goi [sdt] ngay"); try chk("zalo +84912345678", "zalo [sdt]"); }
test "a run of 10 or more digits is hidden, 9 or fewer that do not look like a phone stay" { try chk("ma 1234567890 xe", "ma [sdt] xe"); try chk("ma 123456789 xe", "ma 123456789 xe"); try chk("ma 12345678901234", "ma [sdt]"); }
test "prices, km, years and dates stay" { try chk("Chao 750tr", "Chao 750tr"); try chk("gia 1.090.123.456 d", "gia 1.090.123.456 d"); try chk("2.250.000.000", "2.250.000.000"); try chk("Odo 60.000 km sx 2019", "Odo 60.000 km sx 2019"); try chk("ngay 01.02.2024", "ngay 01.02.2024"); try chk("1.045.000", "1.045.000"); try chk("0,75 ty", "0,75 ty"); try chk("84.000 km", "84.000 km"); try chk("840tr", "840tr"); }
test "a phone glued to words, many phones, empty and digits only" { try chk("a0912345678b", "a[sdt]b"); try chk("", ""); try chk("0912345678", "[sdt]"); try chk("0912345678 0912345679", "[sdt] [sdt]"); try chk("no digits here", "no digits here"); }
test "a phone stops where its groups stop; the rest stays" { try chk("0912.345.678.901", "[sdt].901"); try chk("0912 345 678 9", "[sdt]"); try chk("0912 345 678 99", "[sdt] 99"); try chk("0912 345 6789 12", "[sdt] 12"); }
test "the plus before a phone goes with it; a lone plus stays" { try chk("+0912345678", "[sdt]"); try chk("a + 5", "a + 5"); }
test "the shortest phone is 9 digits, 8 stays" { try chk("goi 091 234 567 nhe", "goi [sdt] nhe"); try chk("goi 091 234 56 nhe", "goi 091 234 56 nhe"); }
test "a price that starts with 84 is not a phone; the 84 country code with its own group is" { try chk("chao 845.000.000", "chao 845.000.000"); try chk("gia 840 000 000 d", "gia 840 000 000 d"); try chk("goi 84 912 345 678", "goi [sdt]"); try chk("goi 84.912.345.678 nhe", "goi [sdt] nhe"); try chk("goi 84912345678", "goi [sdt]"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
