// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ec-html-mini.zig
// Flo: alias every decl of the source > run its tests
// I/O: ec-html-mini.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ec-html-mini.zig");
const RAW = zsrc.RAW;
const rawAt = zsrc.rawAt;
const closeOf = zsrc.closeOf;
const minify = zsrc.minify;
test "comments and blank runs go; pre and script stay byte for byte" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const src = "<p>a   b</p>\n\n   <!-- note -->\n<pre>  x\n\n  y</pre>\n<script>  if (a <  b) {}\n</script>  <b>c</b>";
try std.testing.expectEqualStrings("<p>a b</p>\n<pre>  x\n\n  y</pre>\n<script>  if (a <  b) {}\n</script> <b>c</b>", try minify(a, src));
try std.testing.expectEqualStrings("<!--[if IE]>x<![endif]-->", try minify(a, "<!--[if IE]>x<![endif]-->"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
