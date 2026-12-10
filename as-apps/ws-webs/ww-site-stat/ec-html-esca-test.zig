// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ec-html-esca.zig
// Flo: alias every decl of the source > run its tests
// I/O: ec-html-esca.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ec-html-esca.zig");
const put = zsrc.put;
const esc = zsrc.esc;
const jsonInScript = zsrc.jsonInScript;
const INLINE = zsrc.INLINE;
const plain = zsrc.plain;
test "plain text of HTML" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
try std.testing.expectEqualStrings("Hi there & you <3", try plain(ar.allocator(), "<h2 id=\"x\">Hi</h2>\n<p>there &amp; <b>you</b> &lt;3</p>"));
}
test "escapes markup, quotes and token braces" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("a&amp;b &lt;i&gt; &quot;q&quot; &#39; &#123;&#123;x&#125;&#125;", try esc(a, "a&b <i> \"q\" ' {{x}}"));
try std.testing.expectEqualStrings("plain", try esc(a, "plain"));
try std.testing.expectEqualStrings("{\"a\":\"<\\/script>\"}", try jsonInScript(a, "{\"a\":\"</script>\"}"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
