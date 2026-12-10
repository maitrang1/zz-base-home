// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the Vietnamese letter table: all 144 vowel forms, case, tones, keys
// Flo: round trip every letter > spot checks > non letters
// I/O: none (pure)
// Run: zig build test -Dfile=ec-viet-tabl-test.zig
// ===================================================================
const std = @import("std"); const tabl = @import("ec-viet-tabl.zig");
test "every vowel form round trips through decomp and comp" { var vow: u8 = 0; while (vow < 12) : (vow += 1) { var ton: u8 = 0; while (ton < 6) : (ton += 1) { for ([_]bool{ false, true }) |upz| { const cpz = tabl.comp(vow, upz, ton); const pie = tabl.decomp(cpz).?; try std.testing.expectEqual(vow, pie.vowl); try std.testing.expectEqual(upz, pie.upzz); try std.testing.expectEqual(ton, pie.tone); } } } }
test "spot checks: ơ ợ Ự y ỹ" { try std.testing.expectEqual(@as(u21, 0x1A1), tabl.comp(tabl.V_OW, false, 0)); try std.testing.expectEqual(@as(u21, 0x1EE3), tabl.comp(tabl.V_OW, false, 5)); try std.testing.expectEqual(@as(u21, 0x1EF0), tabl.comp(tabl.V_UW, true, 5)); try std.testing.expectEqual(@as(u21, 0x1EF9), tabl.comp(tabl.V_Y, false, 4)); try std.testing.expectEqual(@as(u8, 3), tabl.toneOf(0x1EA3)); }
test "plain ascii vowels are tone 0, consonants and digits are not vowels" { try std.testing.expectEqual(@as(u8, 0), tabl.decomp('a').?.tone); try std.testing.expect(tabl.decomp('b') == null); try std.testing.expect(tabl.decomp('7') == null); try std.testing.expect(tabl.decomp(' ') == null); try std.testing.expect(tabl.decomp(0x1F600) == null); }
test "đ and Đ: letter, case fold, not a vowel" { try std.testing.expect(tabl.isLett(0x111) and tabl.isLett(0x110)); try std.testing.expectEqual(@as(u21, 0x111), tabl.lowzOf(0x110)); try std.testing.expectEqual(@as(u21, 0x110), tabl.upzzOf(0x111)); try std.testing.expect(!tabl.isVowl(0x111)); }
test "case folding for ascii, vowels and Latin-1" { try std.testing.expectEqual(@as(u21, 'a'), tabl.lowzOf('A')); try std.testing.expectEqual(@as(u21, 0x1EA1), tabl.lowzOf(0x1EA0)); try std.testing.expectEqual(@as(u21, 0x1EA0), tabl.upzzOf(0x1EA1)); try std.testing.expectEqual(@as(u21, 0xE9), tabl.lowzOf(0xC9)); try std.testing.expectEqual(@as(u21, '1'), tabl.lowzOf('1')); try std.testing.expect(tabl.isUppr('Q') and !tabl.isUppr('q') and !tabl.isUppr('1')); }
test "base keys ignore tone and case, differ per base letter" { try std.testing.expectEqual(tabl.baseKey('a'), tabl.baseKey(0xE1)); try std.testing.expectEqual(tabl.baseKey('A'), tabl.baseKey(0x1EA0)); try std.testing.expect(tabl.baseKey('a') != tabl.baseKey(0x103)); try std.testing.expect(tabl.baseKey('b') != tabl.baseKey('c')); try std.testing.expectEqual(@as(u16, 0), tabl.baseKey('7')); try std.testing.expectEqual(@as(u16, 0), tabl.baseKey(' ')); try std.testing.expectEqual(tabl.baseKey(0x110), tabl.baseKey(0x111)); }
test "isLett: ascii and Vietnamese letters yes, digits punctuation no" { try std.testing.expect(tabl.isLett('z') and tabl.isLett(0x1EA1) and tabl.isLett(0xE0)); try std.testing.expect(!tabl.isLett('5') and !tabl.isLett('-') and !tabl.isLett(0x2026) and !tabl.isLett(0xD7)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
