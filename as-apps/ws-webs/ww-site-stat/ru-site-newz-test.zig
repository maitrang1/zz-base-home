// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-site-newz.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-site-newz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-site-newz.zig");
const fa = zsrc.fa;
const sr = zsrc.sr;
const sc = zsrc.sc;
const jl = zsrc.jl;
const kd = zsrc.kd;
const CF = zsrc.CF;
const GITIGNORE = zsrc.GITIGNORE;
const Opts = zsrc.Opts;
const Result = zsrc.Result;
const NewErro = zsrc.NewErro;
const projectOf = zsrc.projectOf;
const KEEP = zsrc.KEEP;
const baseConfig = zsrc.baseConfig;
const create = zsrc.create;
const setEnabled = zsrc.setEnabled;
test "new from the blank starter, then a duplicate with and without posts" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
var r = Result{};
try create(io, a, "", root, .{ .domain = "a.com", .dry = true }, &r);
try std.testing.expect(!fa.exists(io, try sr.siteDir(a, root, "a.com")));
try std.testing.expect(r.plan.len >= 5);
try create(io, a, "", root, .{ .domain = "a.com" }, &r);
var d = jl.Diag{};
const s = try sr.loadSite(io, a, root, "a.com", &d);
try std.testing.expectEqualStrings("a-com", s.host.project);
try std.testing.expect(!(try sr.load(io, a, root, &d))[0].enabled);
try std.testing.expectError(NewErro.Exists, create(io, a, "", root, .{ .domain = "a.com" }, &r));
try std.testing.expectError(NewErro.BadDomain, create(io, a, "", root, .{ .domain = "A.com" }, &r));
try fa.writeAtomic(io, a, try sr.sitePath(a, root, "a.com", "source/posts/hi/index.md"), "---\ntitle: Hi\n---\nhello");
try create(io, a, "", root, .{ .domain = "b.com", .from = "a.com" }, &r);
try std.testing.expect(fa.exists(io, try sr.sitePath(a, root, "b.com", "source/posts/hi/index.md")));
const sb = try sr.loadSite(io, a, root, "b.com", &d);
try std.testing.expectEqualStrings("b.com", sb.domain.primary);
try std.testing.expectEqualStrings("b.com", sb.domain.brand);
try create(io, a, "", root, .{ .domain = "c.com", .from = "a.com", .no_posts = true }, &r);
try std.testing.expect(!fa.exists(io, try sr.sitePath(a, root, "c.com", "source/posts/hi/index.md")));
try std.testing.expect(fa.exists(io, try sr.sitePath(a, root, "c.com", "source/home.md")));
try std.testing.expectError(NewErro.NoSource, create(io, a, "", root, .{ .domain = "d.com", .from = "zz.com" }, &r));
try std.testing.expect(try setEnabled(io, a, root, "b.com", true));
try std.testing.expect(!try setEnabled(io, a, root, "b.com", true));
try std.testing.expect(fa.exists(io, try std.fs.path.join(a, &.{ root, ".gitignore" })));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
