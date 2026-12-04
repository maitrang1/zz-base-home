// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for id-pubi-keyz: format, check char typos, swaps, uniqueness
// Flo: make ids > assert shape > mutate every char > assert rejected > 1M uniqueness
// I/O: Io random (testing) > pass or fail
// Run: zig build test
// ===================================================================
const std = @import("std"); const pubi = @import("id-pubi-keyz.zig");
test "alpha has 32 unique chars, none of i l o u" { try std.testing.expectEqual(@as(usize, 32), pubi.CF.alph.len); for (pubi.CF.alph, 0..) |chrz, indx| { try std.testing.expect(std.mem.indexOfScalar(u8, "ilou", chrz) == null); try std.testing.expect(std.mem.indexOfScalar(u8, pubi.CF.alph, chrz).? == indx); } }
test "alpha step has order 31 so the weights repeat only at 31" { var curr: u8 = 1; var step: u32 = 0; while (true) { curr = pubi.gfMulz(curr, 2); step += 1; if (curr == 1) break; try std.testing.expect(step < 40); } try std.testing.expectEqual(@as(u32, 31), step); try std.testing.expectEqual(pubi.weiz(0), pubi.weiz(31)); }
test "made id is 36 chars, pa_ prefix, valid" { const idzz = pubi.pubiMake(std.testing.io); try std.testing.expectEqual(@as(usize, 36), idzz.len); try std.testing.expect(std.mem.startsWith(u8, &idzz, "pa_")); try std.testing.expect(pubi.pubiOkay(&idzz)); }
test "every single-char typo is rejected" { const idzz = pubi.pubiMake(std.testing.io); var indx: usize = 3; while (indx < idzz.len) : (indx += 1) { for (pubi.CF.alph) |chrz| { if (chrz == idzz[indx]) continue; var copy = idzz; copy[indx] = chrz; try std.testing.expect(!pubi.pubiOkay(&copy)); } } }
test "every adjacent swap of different chars is rejected" { var rept: u32 = 0; while (rept < 200) : (rept += 1) { const idzz = pubi.pubiMake(std.testing.io); var indx: usize = 3; while (indx + 1 < idzz.len) : (indx += 1) { if (idzz[indx] == idzz[indx + 1]) continue; var copy = idzz; copy[indx] = idzz[indx + 1]; copy[indx + 1] = idzz[indx]; try std.testing.expect(!pubi.pubiOkay(&copy)); } } }
test "bad shape is rejected" { try std.testing.expect(!pubi.pubiOkay("")); try std.testing.expect(!pubi.pubiOkay("pa_")); const idzz = pubi.pubiMake(std.testing.io); try std.testing.expect(!pubi.pubiOkay(idzz[0..35])); var upzz = idzz; upzz[5] = std.ascii.toUpper(upzz[5]); if (upzz[5] != idzz[5]) try std.testing.expect(!pubi.pubiOkay(&upzz)); var wron = idzz; wron[0] = 'x'; try std.testing.expect(!pubi.pubiOkay(&wron)); var badc = idzz; badc[10] = 'u'; try std.testing.expect(!pubi.pubiOkay(&badc)); }
test "1M ids are unique" { var seen = std.AutoHashMap(u64, void).init(std.testing.allocator); defer seen.deinit(); try seen.ensureTotalCapacity(1_000_000); var cnt: u32 = 0; while (cnt < 1_000_000) : (cnt += 1) { const idzz = pubi.pubiMake(std.testing.io); const hash = std.hash.Wyhash.hash(0, &idzz); const gotz = try seen.getOrPut(hash); try std.testing.expect(!gotz.found_existing); } }
test "shard is the first 2 random chars" { const idzz = pubi.pubiMake(std.testing.io); try std.testing.expectEqualStrings(idzz[3..5], pubi.pubiShar(&idzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
