// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for rl-rule-ngin.zig
// Flo: alias every decl of the source > run its tests
// I/O: rl-rule-ngin.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("rl-rule-ngin.zig");
const bc = zsrc.bc;
const rm = zsrc.rm;
const headerLines = zsrc.headerLines;
const regexEsc = zsrc.regexEsc;
const redirect = zsrc.redirect;
const text = zsrc.text;
const render = zsrc.render;
test "a literal path in an nginx regex is escaped" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
try std.testing.expectEqualStrings("/a\\.b/", try regexEsc(ar.allocator(), "/a.b/"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
