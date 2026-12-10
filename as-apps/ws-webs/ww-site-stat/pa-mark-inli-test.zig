// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-mark-inli.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-mark-inli.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-mark-inli.zig");
const nd = zsrc.nd;
const ent = zsrc.ent;
const Node = zsrc.Node;
const Ref = zsrc.Ref;
const RefMap = zsrc.RefMap;
const Opts = zsrc.Opts;
const Delim = zsrc.Delim;
const Bracket = zsrc.Bracket;
const isPunct = zsrc.isPunct;
const isWs = zsrc.isWs;
const isUniWs = zsrc.isUniWs;
const isUniPunct = zsrc.isUniPunct;
const decodeAt = zsrc.decodeAt;
const decodeBefore = zsrc.decodeBefore;
const tagName = zsrc.tagName;
const skipWs = zsrc.skipWs;
const openTagLen = zsrc.openTagLen;
const closeTagLen = zsrc.closeTagLen;
const htmlTagLen = zsrc.htmlTagLen;
const entityAt = zsrc.entityAt;
const unescapeString = zsrc.unescapeString;
const URL_KEEP = zsrc.URL_KEEP;
const normalizeUri = zsrc.normalizeUri;
const normalizeLabel = zsrc.normalizeLabel;
const foldCp = zsrc.foldCp;
const S = zsrc.S;
const processEmphasis = zsrc.processEmphasis;
const parseInto = zsrc.parseInto;
const parseReference = zsrc.parseReference;
const atLineEnd = zsrc.atLineEnd;
test "unescape, entities and URL normalize" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("a*b&c\u{a0}", try unescapeString(a, "a\\*b&amp;c&nbsp;"));
try std.testing.expectEqualStrings("/a%20b%5B%C3%A4%5D", try normalizeUri(a, "/a b[ä]", false));
try std.testing.expectEqualStrings("{{site.origin}}/x%20y", try normalizeUri(a, "{{site.origin}}/x y", true));
try std.testing.expectEqualStrings("foo bar", try normalizeLabel(a, "  Foo \n BAR "));
try std.testing.expectEqual(@as(?usize, 7), openTagLen("<a b=1>"));
try std.testing.expectEqual(@as(?usize, null), openTagLen("<a b=>"));
try std.testing.expectEqual(@as(?usize, 5), closeTagLen("</a >x"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
