// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the AI gate: asked only when empty and hinted
// Flo: hand-made folded texts + stored flags > wantOf > compare the bit mask
// I/O: none (pure)
// Run: zig build test -Dfile=ru-revi-cand-test.zig
// ===================================================================
const std = @import("std"); const cd = @import("ru-revi-cand.zig"); const ck = @import("ru-revi-chek.zig"); const nb = @import("ru-extr-numb.zig"); const T = std.testing;
fn bit(fld: ck.Fld) u16 { return ck.bitOf(fld); }
const PRC: u16 = 3;
test "nothing to read: no digits and no words = no call" { try T.expectEqual(@as(u16, 0), cd.wantOf(.{}, "xe dep lam")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{}, "")); }
test "price: a number with a money unit or a price word asks both roles; found prices do not ask" { try T.expectEqual(PRC, cd.wantOf(.{}, "xe dep 750tr ban gap")); try T.expectEqual(PRC, cd.wantOf(.{}, "gia 750")); try T.expectEqual(PRC, cd.wantOf(.{}, "chao 2ty 250tr")); try T.expectEqual(PRC, cd.wantOf(.{}, "1.145tr")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{ .publ = true }, "xe dep 750tr")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{ .priv = true }, "xe dep 750tr")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{}, "gia tot")); }
test "price: a warning asks even without a hint" { const w = nb.warnBit("price_multi"); try T.expectEqual(PRC, cd.wantOf(.{ .warn = w }, "xe dep")); try T.expectEqual(PRC, cd.wantOf(.{ .warn = nb.warnBit("price_range") }, "xe")); }
test "km: unit words and v ask; found km does not" { try T.expectEqual(bit(.km), cd.wantOf(.{}, "odo 7v ")); try T.expectEqual(bit(.km), cd.wantOf(.{}, "chay 74000")); try T.expectEqual(bit(.km), cd.wantOf(.{}, "60.000 km")); try T.expectEqual(bit(.km), cd.wantOf(.{}, "7 van")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{ .km = true }, "60.000 km")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{}, "km tot")); try T.expectEqual(bit(.km), cd.wantOf(.{ .warn = nb.warnBit("km_multi") }, "xe")); }
test "year: a lone year number asks; a year already found, or a price-like 4 digits, do not" { try T.expectEqual(bit(.year), cd.wantOf(.{}, "mazda cx8 premium 2024")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{ .year = true }, "mazda cx8 premium 2024")); try T.expectEqual(PRC, cd.wantOf(.{}, "xe 2020tr")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{}, "xe 1850")); try T.expectEqual(bit(.year), cd.wantOf(.{ .warn = nb.warnBit("year_multi") }, "xe")); }
test "gear: words ask even with no digit; found gear does not" { try T.expectEqual(bit(.gear), cd.wantOf(.{}, "xe so tu dong")); try T.expectEqual(bit(.gear), cd.wantOf(.{}, "xe so tay")); try T.expectEqual(bit(.gear), cd.wantOf(.{}, "xe auto full")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{ .gear = true }, "xe auto full")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{}, "xe autobot")); }
test "load: tan and khoi need a digit" { try T.expectEqual(bit(.ton_kg), cd.wantOf(.{}, "xe tai 1,5 tan")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{}, "xe tai tan tan")); try T.expectEqual(bit(.vol_l), cd.wantOf(.{}, "bon 2 khoi")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{ .vol = true }, "bon 2 khoi")); try T.expectEqual(@as(u16, 0), cd.wantOf(.{ .ton = true }, "xe tai 1,5 tan")); }
test "several fields at once add their bits" { try T.expectEqual(PRC | bit(.km) | bit(.year), cd.wantOf(.{}, "odo 7v chao 750tr doi 2020")); try T.expectEqual(bit(.km) | bit(.year), cd.wantOf(.{ .publ = true, .priv = true }, "odo 7v chao 750tr doi 2020")); }
test "warnOf reads the stored warn list into bits; unknown names and empty text give nothing" { try T.expectEqual(@as(u16, 0), cd.warnOf("")); try T.expectEqual(nb.warnBit("price_multi") | nb.warnBit("km_range"), cd.warnOf("price_multi,km_range")); try T.expectEqual(@as(u16, 0), cd.warnOf("bogus,,x")); try T.expectEqual(nb.warnBit("vol_range"), cd.warnOf("bogus,vol_range")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
