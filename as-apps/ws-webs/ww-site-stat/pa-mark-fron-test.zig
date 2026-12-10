// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-mark-fron.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-mark-fron.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-mark-fron.zig");
const clk = zsrc.clk;
const Front = zsrc.Front;
const Diag = zsrc.Diag;
const FrontErro = zsrc.FrontErro;
const KEYS = zsrc.KEYS;
const unquote = zsrc.unquote;
const listOf = zsrc.listOf;
const set = zsrc.set;
const parse = zsrc.parse;
test "header fields, inline and block tag lists, body line" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = Diag{};
const f = try parse(a, "---\ntitle: \"Hello: world\"\ndate: 2026-10-01\ntags: [a, 'b c']\ndraft: false\n---\n# Body\n", &d);
try std.testing.expectEqualStrings("Hello: world", f.title);
try std.testing.expectEqual(@as(usize, 2), f.tags.len);
try std.testing.expectEqualStrings("b c", f.tags[1]);
try std.testing.expectEqualStrings("# Body\n", f.body);
try std.testing.expectEqual(@as(usize, 7), f.body_line);
const g = try parse(a, "---\ntags:\n  - x\n  - y\ntitle: T\n---\nz", &d);
try std.testing.expectEqual(@as(usize, 2), g.tags.len);
try std.testing.expectEqualStrings("T", g.title);
const none = try parse(a, "# no header\n", &d);
try std.testing.expect(!none.has_header);
}
test "unknown key, bad date and unclosed header are refused with the line" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = Diag{};
try std.testing.expectError(FrontErro.BadFront, parse(a, "---\ntitle: x\ntitel: y\n---\n", &d));
try std.testing.expectEqual(@as(usize, 3), d.line);
try std.testing.expectEqualStrings("titel", d.key);
try std.testing.expectError(FrontErro.BadFront, parse(a, "---\ndate: 01/02/2026\n---\n", &d));
try std.testing.expectError(FrontErro.Unclosed, parse(a, "---\ntitle: x\n", &d));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
