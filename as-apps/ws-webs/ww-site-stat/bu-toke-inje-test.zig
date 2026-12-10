// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-toke-inje.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-toke-inje.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-toke-inje.zig");
const he = zsrc.he;
const CF = zsrc.CF;
const Var = zsrc.Var;
const Arg = zsrc.Arg;
const Src = zsrc.Src;
const Err = zsrc.Err;
const TokErro = zsrc.TokErro;
const Hooks = zsrc.Hooks;
const Job = zsrc.Job;
const lineOf = zsrc.lineOf;
const fail = zsrc.fail;
const lookup = zsrc.lookup;
const parseArgs = zsrc.parseArgs;
const closeOf = zsrc.closeOf;
const inject = zsrc.inject;
const check = zsrc.check;
pub const T = struct {
pub fn partial(_: *anyopaque, name: []const u8) anyerror!?Src {
if (std.mem.eql(u8, name, "head")) return .{ .text = "<title>{{page.title}}</title>", .file = "partials/head.html" };
if (std.mem.eql(u8, name, "loop")) return .{ .text = "{{partial:loop}}", .file = "partials/loop.html" };
return null;
}
pub fn string(_: *anyopaque, key: []const u8) ?[]const u8 {
return if (std.mem.eql(u8, key, "nav.home")) "Home & more" else null;
}
fn comp(_: *anyopaque, name: []const u8, args: []const Arg, body: ?[]const u8, _: *Err) anyerror![]const u8 {
if (std.mem.eql(u8, name, "box")) return std.mem.concat(std.heap.page_allocator, u8, &.{ "<div>", body orelse "", "</div>" });
return std.mem.concat(std.heap.page_allocator, u8, &.{ "<", name, " ", if (args.len > 0) args[0].v else "", ">" });
}
fn hasBody(name: []const u8) bool {
return std.mem.eql(u8, name, "box");
}
};
test "vars escape unless raw; partials recurse; strings escape; block components nest" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var dummy: u8 = 0;
var err = Err{};
const vars = [_]Var{ .{ .k = "page.title", .v = "A <b>" }, .{ .k = "page.content", .v = "<p>x</p>", .raw = true } };
const j = Job{ .a = a, .vars = &vars, .hooks = .{ .ctx = &dummy, .partial = T.partial, .string = T.string, .comp = T.comp, .has_body = T.hasBody }, .err = &err };
const r = try inject(j, "{{partial:head}}{{page.content}}{{i18n:nav.home}}", "t.html", 0);
try std.testing.expectEqualStrings("<title>A &lt;b&gt;</title><p>x</p>Home &amp; more", r);
try std.testing.expectEqualStrings("<div>a<div>b</div></div>", try inject(j, "{{c:box}}a{{c:box}}b{{/c}}{{/c}}", "t.html", 0));
}
test "unknown token, missing partial and runaway nesting fail with file:line" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var dummy: u8 = 0;
var err = Err{};
const j = Job{ .a = a, .vars = &.{}, .hooks = .{ .ctx = &dummy, .partial = T.partial, .string = T.string, .comp = T.comp, .has_body = T.hasBody }, .err = &err };
try std.testing.expectError(TokErro.Token, inject(j, "a\nb {{page.nope}}", "x.html", 0));
try std.testing.expectEqual(@as(usize, 2), err.line);
try std.testing.expectEqualStrings("{{page.nope}}", err.token);
try std.testing.expectError(TokErro.Token, inject(j, "{{partial:none}}", "x.html", 0));
try std.testing.expectError(TokErro.Token, inject(j, "{{partial:loop}}", "x.html", 0));
try std.testing.expectError(TokErro.Token, inject(j, "{{c:box}}open", "x.html", 0));
try std.testing.expectError(TokErro.Token, inject(j, "{{i18n:nope}}", "x.html", 0));
try std.testing.expect(check("ok {{site.brand}} {{c:x a=1}}") == null);
try std.testing.expectEqualStrings("{{foo}}", check("a\n{{foo}}").?.token);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
