// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-mark-code.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-mark-code.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-mark-code.zig");
const KW_C = zsrc.KW_C;
const Style = zsrc.Style;
const styleOf = zsrc.styleOf;
const esc = zsrc.esc;
const span = zsrc.span;
const isKw = zsrc.isKw;
const highlight = zsrc.highlight;
test "keywords, strings, comments, numbers get classes; text stays escaped" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var out: std.ArrayListUnmanaged(u8) = .empty;
try std.testing.expect(try highlight(a, &out, "zig", "const x = \"a<b\"; // 42\nreturn 7;"));
try std.testing.expectEqualStrings("<span class=\"tok-k\">const</span> x = <span class=\"tok-s\">&quot;a&lt;b&quot;</span>; <span class=\"tok-c\">// 42</span>\n<span class=\"tok-k\">return</span> <span class=\"tok-n\">7</span>;", out.items);
out = .empty;
try std.testing.expect(!try highlight(a, &out, "brainfuck", "+++"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
