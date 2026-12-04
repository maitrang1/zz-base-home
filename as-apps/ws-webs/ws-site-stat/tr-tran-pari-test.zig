// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for tr-tran-pari.zig
// Flo: alias every decl of the source > run its tests
// I/O: tr-tran-pari.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("tr-tran-pari.zig");
const mh = zsrc.mh;
const mf = zsrc.mf;
const ha = zsrc.ha;
const lessStr = zsrc.lessStr;
const tokens = zsrc.tokens;
const sameList = zsrc.sameList;
const strings = zsrc.strings;
const markdown = zsrc.markdown;
const TEXT_ATTRS = zsrc.TEXT_ATTRS;
const isText = zsrc.isText;
const Skel = zsrc.Skel;
const see = zsrc.see;
const skeleton = zsrc.skeleton;
const sameSkeleton = zsrc.sameSkeleton;
const html = zsrc.html;
test "markdown parity: a good translation passes, structure or fixed-field changes fail" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const src = "---\ntitle: Hi\ndate: 2026-10-01\ntags: [a]\n---\n## One\n\nText [link](/x/) {{site.brand}}\n";
try std.testing.expectEqual(@as(?[]const u8, null), try markdown(a, src, "---\ntitle: Chào\ndate: 2026-10-01\ntags: [a]\n---\n## Một\n\nChữ [liên kết](/x/) {{site.brand}}\n"));
try std.testing.expect((try markdown(a, src, "---\ntitle: Chào\ndate: 2026-10-02\ntags: [a]\n---\n## Một\n\nChữ [liên kết](/x/) {{site.brand}}\n")) != null);
try std.testing.expect((try markdown(a, src, "---\ntitle: Chào\ndate: 2026-10-01\ntags: [a]\n---\nChữ [liên kết](/x/) {{site.brand}}\n")) != null);
try std.testing.expect((try markdown(a, src, "---\ntitle: Chào\ndate: 2026-10-01\ntags: [a]\n---\n## Một\n\nChữ [liên kết](/x/) {{site.domain}}\n")) != null);
}
test "html parity: text may change, tags and URLs may not" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const src = "<html lang=\"en\"><body><h1>Sale</h1><img src=\"a.jpg\" alt=\"A\"><a href=\"/buy/\">Buy</a></body></html>";
try std.testing.expectEqual(@as(?[]const u8, null), try html(a, src, "<html lang=\"vi\"><body><h1>Giảm giá</h1><img src=\"a.jpg\" alt=\"Ảnh\"><a href=\"/buy/\">Mua</a></body></html>"));
try std.testing.expect((try html(a, src, "<html lang=\"vi\"><body><h1>Giảm giá</h1><img src=\"b.jpg\" alt=\"Ảnh\"><a href=\"/buy/\">Mua</a></body></html>")) != null);
try std.testing.expect((try html(a, src, "<html lang=\"vi\"><body><h1>Giảm giá</h1><a href=\"/buy/\">Mua</a></body></html>")) != null);
try std.testing.expect((try strings(a, "Hi {{site.brand}}", "Chào")) != null);
try std.testing.expect((try html(a, src, "<html lang=\"vi\"><body><h1>Giảm giá</h1><img src=\"a.jpg\" alt=\"Ảnh\" onerror=\"x()\"><a href=\"/buy/\">Mua</a></body></html>")) != null);
const js = "<p>Hi</p><script>a()</script>";
try std.testing.expectEqual(@as(?[]const u8, null), try html(a, js, "<p>Chào</p><script>a()</script>"));
try std.testing.expect((try html(a, js, "<p>Chào</p><script>b()</script>")) != null);
try std.testing.expect((try html(a, "<meta http-equiv=\"x\" content=\"1\">", "<meta http-equiv=\"x\" content=\"0;url=//e.com\">")) != null);
}
test "markdown parity: raw HTML, a javascript: link or a moved link is refused" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const src = "---\ntitle: Hi\n---\nText [link](/x/) and **bold**.\n";
try std.testing.expectEqual(@as(?[]const u8, null), try markdown(a, src, "---\ntitle: Chào\n---\n**Đậm** và [liên kết](/x/).\n"));
try std.testing.expect((try markdown(a, src, "---\ntitle: Chào\n---\nChữ [liên kết](/y/) và **đậm**.\n")) != null);
try std.testing.expect((try markdown(a, src, "---\ntitle: Chào\n---\nChữ [liên kết](javascript:alert(1)) và **đậm**.\n")) != null);
try std.testing.expect((try markdown(a, src, "---\ntitle: Chào\n---\nChữ [liên kết](/x/) và **đậm** <img src=x onerror=alert(1)>.\n")) != null);
try std.testing.expect((try markdown(a, src, "---\ntitle: Chào\n---\nChữ [liên kết](/x/) và **đậm**.\n\n<script>alert(1)</script>\n")) != null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
