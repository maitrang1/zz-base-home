// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the glossary post-pass
// Flo: pairs per language (global first, longest first) > literal replace > bad files
// I/O: JSON text
// ===================================================================
const std = @import("std"); const glos = @import("ru-tran-glos.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "global pairs first, then the language; longest find first inside a group" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); const js = "{\"_global\":{\"fixes\":[[\"ab\",\"1\"],[\"abcd\",\"2\"]]},\"es\":{\"fixes\":[[\"x\",\"y\"]]},\"fr\":{\"fixes\":[[\"q\",\"z\"]]}}"; const pr = try glos.pairsFor(aa, js, "es"); try eq(@as(usize, 3), pr.len); try eqs("abcd", pr[0].find); try eqs("ab", pr[1].find); try eqs("x", pr[2].find); try eqs("2 1 y", try glos.applyAll(aa, "abcd ab x", pr)); const pf = try glos.pairsFor(aa, js, "de"); try eq(@as(usize, 2), pf.len); }
test "empty glossary means no fixes; empty find is skipped" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try eq(@as(usize, 0), (try glos.pairsFor(aa, "", "es")).len); try eq(@as(usize, 0), (try glos.pairsFor(aa, "  \n", "es")).len); try eq(@as(usize, 0), (try glos.pairsFor(aa, "{\"_global\":{\"fixes\":[[\"\",\"x\"]]}}", "es")).len); try eqs("same", try glos.applyAll(aa, "same", &.{})); }
test "a broken glossary is refused" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try std.testing.expectError(error.BadGloss, glos.pairsFor(aa, "not json", "es")); try std.testing.expectError(error.BadGloss, glos.pairsFor(aa, "[1]", "es")); try std.testing.expectError(error.BadGloss, glos.pairsFor(aa, "{\"es\":{\"fixes\":[[\"a\"]]}}", "es")); try std.testing.expectError(error.BadGloss, glos.pairsFor(aa, "{\"es\":{\"fixes\":5}}", "es")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
