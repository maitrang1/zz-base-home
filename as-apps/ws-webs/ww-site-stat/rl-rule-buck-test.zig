// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for rl-rule-buck.zig
// Flo: alias every decl of the source > run its tests
// I/O: rl-rule-buck.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("rl-rule-buck.zig");
const bc = zsrc.bc;
const rm = zsrc.rm;
const cl = zsrc.cl;
const TYPES = zsrc.TYPES;
const contentType = zsrc.contentType;
const Meta = zsrc.Meta;
const Cond = zsrc.Cond;
const Red = zsrc.Red;
const Rule = zsrc.Rule;
const ObjRed = zsrc.ObjRed;
const HostB = zsrc.HostB;
const render = zsrc.render;
test "content types by extension" {
try std.testing.expectEqualStrings("text/html; charset=utf-8", contentType("a/index.html"));
try std.testing.expectEqualStrings("image/webp", contentType("m/x-480.WEBP"));
try std.testing.expectEqualStrings("application/octet-stream", contentType("x.bin"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
