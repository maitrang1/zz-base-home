// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the text helpers
// Flo: replace > escape > json quote > tokens > lowercase
// I/O: ut-text-repl.zig pure functions, arena allocator
// ===================================================================
const std = @import("std"); const text = @import("ut-text-repl.zig"); const eqs = std.testing.expectEqualStrings;
fn up(_: *anyopaque, keyz: []const u8) ?[]const u8 { if (std.mem.eql(u8, keyz, "a.b")) return "AB"; if (std.mem.eql(u8, keyz, "empty")) return ""; return null; }
test "replFirst changes only the first match, keeps text without a match" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try eqs("X-a-a", try text.replFirst(aa, "a-a-a", "a", "X")); try eqs("abc", try text.replFirst(aa, "abc", "zz", "X")); try eqs("$&$1", try text.replFirst(aa, "{{x}}", "{{x}}", "$&$1")); }
test "replAll changes every match, never re-scans inserted text, empty needle is a no-op" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try eqs("Xa", try text.replAll(aa, "aaa", "aa", "X")); try eqs("bb", try text.replAll(aa, "aa", "a", "b")); try eqs("aaa", try text.replAll(aa, "aaa", "", "x")); try eqs("aa", try text.replAll(aa, "a", "a", "aa")); }
test "htmlEsc escapes & quote apostrophe < >" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); try eqs("&amp;&quot;&#39;&lt;&gt; ok", try text.htmlEsc(arez.allocator(), "&\"'<> ok")); }
test "jsonQuo escapes quote, backslash and control bytes, keeps UTF-8 and slash" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); try eqs("\"a\\\"b\\\\c\\n\\u0001/é\"", try text.jsonQuo(arez.allocator(), "a\"b\\c\n\x01/é")); }
test "tokeAll resolves known keys, keeps unknown and malformed tokens, empty value allowed" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); var dmy: u8 = 0; try eqs("1 AB 2 {{zz}} {{ a }} {{a.b 3 [] {{}}", try text.tokeAll(arez.allocator(), "1 {{a.b}} 2 {{zz}} {{ a }} {{a.b 3 [] {{}}", &dmy, up)); try eqs("x\\y", try text.tokeAll(arez.allocator(), "x{{empty}}\\y", &dmy, up)); }
test "lowzText: ASCII, Latin-1, Vietnamese, Cyrillic, Greek final sigma, dotted I" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); try eqs("run commands", try text.lowzText(aa, "Run COMMANDS")); try eqs("ça été à", try text.lowzText(aa, "ÇA ÉTÉ À")); try eqs("bắt đầu ở đây", try text.lowzText(aa, "BẮT ĐẦU Ở ĐÂY")); try eqs("привет мир", try text.lowzText(aa, "ПРИВЕТ МИР")); try eqs("ёж", try text.lowzText(aa, "Ёж")); try eqs("οδυσσεύς σοφία", try text.lowzText(aa, "ΟΔΥΣΣΕΎΣ ΣΟΦΊΑ")); try eqs("i\u{307}x", try text.lowzText(aa, "İX")); try eqs("日本語 abc", try text.lowzText(aa, "日本語 ABC")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
