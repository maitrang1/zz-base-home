// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the zip path list
// Flo: cut at depth > folders end with / > sorted and unique
// I/O: name lists
// ===================================================================
const std = @import("std"); const tree = @import("ru-pack-tree.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "depth 4 cuts deeper paths to their folder; parents are listed once" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); const nams = [_][]const u8{ "app/b.txt", "app/a/c/d.txt", "app/a/c/e/f/g.txt", "app/a/c/e/h.txt" }; const got = try tree.cutList(aa, &nams, 4); const want = [_][]const u8{ "app/", "app/a/", "app/a/c/", "app/a/c/d.txt", "app/a/c/e/", "app/b.txt" }; try eq(@as(usize, want.len), got.len); for (want, 0..) |wnt, idx| try eqs(wnt, got[idx]); }
test "depth 2 and a folder entry" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); const nams = [_][]const u8{ "app/x/y.txt", "app/z/" }; const got = try tree.cutList(aa, &nams, 2); try eq(@as(usize, 3), got.len); try eqs("app/", got[0]); try eqs("app/x/", got[1]); try eqs("app/z/", got[2]); }
test "depth 1 keeps only the wrapper" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const nams = [_][]const u8{ "app/x/y.txt", "app/a.txt" }; const got = try tree.cutList(arez.allocator(), &nams, 1); try eq(@as(usize, 1), got.len); try eqs("app/", got[0]); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
