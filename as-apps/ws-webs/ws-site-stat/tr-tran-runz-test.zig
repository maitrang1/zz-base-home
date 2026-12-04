// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for tr-tran-runz.zig
// Flo: alias every decl of the source > run its tests
// I/O: tr-tran-runz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("tr-tran-runz.zig");
const ctxm = zsrc.ctxm;
const out = zsrc.out;
const cl = zsrc.cl;
const sc = zsrc.sc;
const sr = zsrc.sr;
const jl = zsrc.jl;
const fa = zsrc.fa;
const kd = zsrc.kd;
const il = zsrc.il;
const hc = zsrc.hc;
const tp = zsrc.tp;
const cb = zsrc.cb;
const ds = zsrc.ds;
const CF = zsrc.CF;
const Kind = zsrc.Kind;
const StateRow = zsrc.StateRow;
const State = zsrc.State;
const Item = zsrc.Item;
const Run = zsrc.Run;
const sha = zsrc.sha;
const langName = zsrc.langName;
const chain = zsrc.chain;
const clean = zsrc.clean;
const Msg = zsrc.Msg;
const ChatReq = zsrc.ChatReq;
const Answer = zsrc.Answer;
const ask = zsrc.ask;
const prompt = zsrc.prompt;
const isKept = zsrc.isKept;
const keepWords = zsrc.keepWords;
const countWord = zsrc.countWord;
const inText = zsrc.inText;
const lostWord = zsrc.lostWord;
const flatStrings = zsrc.flatStrings;
const sortedKeys = zsrc.sortedKeys;
const nested = zsrc.nested;
const needs = zsrc.needs;
const plan = zsrc.plan;
const tryChain = zsrc.tryChain;
const stringsCheck = zsrc.stringsCheck;
const mdCheck = zsrc.mdCheck;
const htmlCheck = zsrc.htmlCheck;
const saveState = zsrc.saveState;
const loadState = zsrc.loadState;
const doItem = zsrc.doItem;
const run = zsrc.run;
test "kept words are counted as whole words, any case" {
try std.testing.expectEqual(@as(usize, 2), countWord("Email me, email you; emails no", "email"));
try std.testing.expectEqual(@as(usize, 0), countWord("this ghi", "hi"));
try std.testing.expectEqual(@as(usize, 1), countWord("好 blog 好", "blog"));
const w = [_][]const u8{ "blog", "chat" };
try std.testing.expectEqualStrings("blog", lostWord(&w, "my blog and chat", "toi chat va nhat ky").?);
try std.testing.expect(lostWord(&w, "my blog and chat", "toi blog va chat") == null);
}
test "answers lose code fences and echoed markers; nested strings are stable" {
try std.testing.expectEqualStrings("# Hi", clean("```markdown\n# Hi\n```\n"));
try std.testing.expectEqualStrings("x", clean("BEGIN-DOCUMENT\nx\nEND-DOCUMENT"));
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var m: il.Strings = .empty;
try m.put(a, "nav.home", "Trang chủ");
try m.put(a, "nav.blog", "Bài viết");
try m.put(a, "footer", "x");
try std.testing.expectEqualStrings("{\n  \"footer\": \"x\",\n  \"nav\": {\n    \"blog\": \"Bài viết\",\n    \"home\": \"Trang chủ\"\n  }\n}\n", try nested(a, m));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
