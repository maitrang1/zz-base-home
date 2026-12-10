// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for sv-serv-runz.zig
// Flo: alias every decl of the source > run its tests
// I/O: sv-serv-runz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("sv-serv-runz.zig");
const ctxm = zsrc.ctxm;
const out = zsrc.out;
const sc = zsrc.sc;
const sr = zsrc.sr;
const jl = zsrc.jl;
const fa = zsrc.fa;
const rs = zsrc.rs;
const br = zsrc.br;
const CF = zsrc.CF;
const Shared = zsrc.Shared;
const pctDecode = zsrc.pctDecode;
const mapPath = zsrc.mapPath;
const answer = zsrc.answer;
const run = zsrc.run;
test "request paths map inside the folder only" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("index.html", (try mapPath(a, "/?x=1", "")).?);
try std.testing.expectEqualStrings("blogs/a b/index.html", (try mapPath(a, "/blogs/a%20b/", "")).?);
try std.testing.expectEqualStrings("x.css", (try mapPath(a, "/base/x.css", "/base")).?);
try std.testing.expect((try mapPath(a, "/../etc/passwd", "")) == null);
try std.testing.expect((try mapPath(a, "/a/%2e%2e/b", "")) == null);
try std.testing.expect((try mapPath(a, "/other/x", "/base")) == null);
try std.testing.expect((try mapPath(a, "/a.. /b", "")) == null and (try mapPath(a, "/x:y", "")) == null and (try mapPath(a, "/nul.txt", "")) == null);
try std.testing.expectEqualStrings(".well-known/a.txt", (try mapPath(a, "/.well-known/a.txt", "")).?);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
