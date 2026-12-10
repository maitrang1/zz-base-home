// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-json-load.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-json-load.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-json-load.zig");
const Diag = zsrc.Diag;
const stripBom = zsrc.stripBom;
const stringBefore = zsrc.stringBefore;
const keyBefore = zsrc.keyBefore;
const whyOf = zsrc.whyOf;
const parse = zsrc.parse;
const Demo = zsrc.Demo;
test "partial object keeps defaults; unknown key and wrong type are named" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = Diag{};
const v = try parse(Demo, a, "\xEF\xBB\xBF{ \"n\": 5, \"sub\": {} }", &d);
try std.testing.expectEqual(@as(u8, 5), v.n);
try std.testing.expectEqualStrings("x", v.name);
d = .{};
try std.testing.expectError(error.UnknownField, parse(Demo, a, "{\n  \"nmae\": \"y\"\n}", &d));
try std.testing.expectEqualStrings("nmae", d.key);
try std.testing.expectEqual(@as(u64, 2), d.line);
d = .{};
try std.testing.expectError(error.InvalidCharacter, parse(Demo, a, "{ \"n\": \"ten\" }", &d));
try std.testing.expectEqualStrings("n", d.key);
d = .{};
try std.testing.expectError(error.UnknownField, parse(Demo, a, "{ \"sub\": { \"of\": true } }", &d));
try std.testing.expectEqualStrings("of", d.key);
d = .{};
try std.testing.expectError(error.SyntaxError, parse(Demo, a, "{ \"n\": 1,, }", &d));
try std.testing.expectEqualStrings("not valid JSON", d.why);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
