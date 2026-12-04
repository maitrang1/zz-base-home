// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-html-attr.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-html-attr.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-html-attr.zig");
const Attr = zsrc.Attr;
const Tag = zsrc.Tag;
const URL_ATTRS = zsrc.URL_ATTRS;
const get = zsrc.get;
const isNameChar = zsrc.isNameChar;
const parseTag = zsrc.parseTag;
const build = zsrc.build;
const TagFn = zsrc.TagFn;
const rawTextEnd = zsrc.rawTextEnd;
const eachTag = zsrc.eachTag;
const UrlFn = zsrc.UrlFn;
const UrlCtx = zsrc.UrlCtx;
const urlTag = zsrc.urlTag;
const eachUrl = zsrc.eachUrl;
const isRelative = zsrc.isRelative;
const T = zsrc.T;
test "relative URLs in src, href and srcset rewritten; scripts, comments, absolute URLs untouched" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var dummy: u8 = 0;
const html = "<p><img src=\"a.jpg\" alt=\"x\" srcset=\"a-1.jpg 1x, /b.jpg 2x\"><a href='https://x.test/'>l</a><!-- <img src=\"c.jpg\"> --><script>var s='<img src=\"d.jpg\">';</script><a href=doc.pdf>d</a></p>";
const r = try eachUrl(a, html, &dummy, T.up);
try std.testing.expectEqualStrings("<p><img src=\"/p/a.jpg\" alt=\"x\" srcset=\"/p/a-1.jpg 1x, /b.jpg 2x\"><a href='https://x.test/'>l</a><!-- <img src=\"c.jpg\"> --><script>var s='<img src=\"d.jpg\">';</script><a href=\"/p/doc.pdf\">d</a></p>", r);
try std.testing.expect(isRelative("img/a.png") and !isRelative("mailto:x@y") and !isRelative("#top") and isRelative("a:b/c") == false);
try std.testing.expectEqualStrings("<b>", try eachUrl(a, "<b>", &dummy, T.up));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
