// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-page-buil.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-page-buil.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-page-buil.zig");
const bc = zsrc.bc;
const fa = zsrc.fa;
const sc = zsrc.sc;
const jl = zsrc.jl;
const ti = zsrc.ti;
const pr = zsrc.pr;
const ha = zsrc.ha;
const ip = zsrc.ip;
const si = zsrc.si;
const lj = zsrc.lj;
const ah = zsrc.ah;
const clk = zsrc.clk;
const mp = zsrc.mp;
const CF = zsrc.CF;
const PageJson = zsrc.PageJson;
const Ref = zsrc.Ref;
const fixRef = zsrc.fixRef;
const ownTitle = zsrc.ownTitle;
const DescCtx = zsrc.DescCtx;
const seeDesc = zsrc.seeDesc;
const ownDesc = zsrc.ownDesc;
const withShell = zsrc.withShell;
const isLangDir = zsrc.isLangDir;
const TitleDesc = zsrc.TitleDesc;
const titleDesc = zsrc.titleDesc;
const versionLangs = zsrc.versionLangs;
const wantedLangs = zsrc.wantedLangs;
const listed = zsrc.listed;
const scanLangs = zsrc.scanLangs;
const run = zsrc.run;
test "own title is read from the author's head" {
try std.testing.expectEqualStrings("Sale", ownTitle("<html><head><title> Sale </title></head>"));
try std.testing.expectEqualStrings("", ownTitle("<p>x</p>"));
}
test "own description is read from the author's meta tag" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
try std.testing.expectEqualStrings("Giảm giá", ownDesc(ar.allocator(), "<head><meta charset=\"utf-8\"><meta name=\"Description\" content=\" Giảm giá \"></head>"));
try std.testing.expectEqualStrings("", ownDesc(ar.allocator(), "<head><meta name=\"robots\" content=\"x\"></head>"));
}
test "the shared header goes after <body>, the footer and scripts before </body>, without new lines" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("<html><BODY class=\"x\">{{partial:header}}\n<p>Hi</p>\n{{partial:footer}}{{page.scripts}}</body></html>", (try withShell(a, "<html><BODY class=\"x\">\n<p>Hi</p>\n</body></html>", true, true)).?);
try std.testing.expectEqualStrings("<body>\n</body>", (try withShell(a, "<body>\n</body>", false, false)).?);
try std.testing.expect((try withShell(a, "<p>no body</p>", true, true)) == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
