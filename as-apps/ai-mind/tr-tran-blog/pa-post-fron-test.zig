// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the post front matter
// Flo: parse LF and CRLF > values > build swaps title and excerpt only > bad posts
// I/O: post text
// ===================================================================
const std = @import("std"); const fron = @import("pa-post-fron.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
test "parse reads title, excerpt and body" { const pst = try fron.parse("---\ntitle: Hello World\ndate: 2026-01-02\nexcerpt: Short one\n---\n\n## Hi\n"); try eqs("Hello World", pst.titl); try eqs("Short one", pst.exce); try eqs("\n## Hi\n", pst.body); try eq(true, pst.has_titl); try eqs("title: Hello World\ndate: 2026-01-02\nexcerpt: Short one", pst.fmzz); }
test "CRLF posts and a closing line at the end of file" { const pst = try fron.parse("---\r\ntitle: A\r\n---\r\nBody"); try eqs("A", pst.titl); try eqs("Body", pst.body); const p2 = try fron.parse("---\ntitle: B\n---"); try eqs("", p2.body); }
test "build changes only the title and excerpt lines" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); const pst = try fron.parse("---\ntitle: Hello\ndate: 2026-01-02\nexcerpt: Short\n---\nBody\n"); const got = try fron.build(aa, pst, "Hola", "Corto", "Cuerpo\n"); try eqs("---\ntitle: Hola\ndate: 2026-01-02\nexcerpt: Corto\n---\nCuerpo\n", got); const p2 = try fron.parse("---\ndate: 2026-01-02\n---\nX"); try eqs("---\ndate: 2026-01-02\n---\nY", try fron.build(aa, p2, "t", "e", "Y")); }
test "no front matter or an open one is a bad post" { try std.testing.expectError(error.BadPost, fron.parse("Just text")); try std.testing.expectError(error.BadPost, fron.parse("---\ntitle: A\nno close")); try std.testing.expectError(error.BadPost, fron.parse("")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
