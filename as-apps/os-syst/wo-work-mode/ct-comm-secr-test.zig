// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for wo-work-mode secr: usage, init steps, lend, dispatch
// Flo: scratch home > mock git/age-keygen/icacls > run each sub-command > check facts, calls, files
// I/O: scratch dir under .zig-cache/tmp > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const secr = @import("ct-comm-secr.zig");
const docs = @import("ct-comm-docs.zig");
const mock = @import("te-mock-runn.zig");
const fixz = @import("te-vaul-fixt.zig");
const gitz = @import("ru-vaul-gitz.zig");
const exit = @import("ct-exit-code.zig");
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
test "no sub-command, an unknown one or stat with extra args is a usage error" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, false);
try std.testing.expectError(exit.Erro.Usag, secr.comm(&fixt.ctxz, &.{}));
try std.testing.expectError(exit.Erro.Usag, secr.comm(&fixt.ctxz, &.{"bogus"}));
try std.testing.expectError(exit.Erro.Usag, secr.comm(&fixt.ctxz, &.{ "stat", "x" }));
}
test "init dry-run: says what it would do, creates nothing, calls nothing" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, false, false);
try std.testing.expectEqual(exit.Code.okay, try secr.comm(&fixt.ctxz, &.{"init"}));
try std.testing.expect(has(buff.written(), "dry-run: would create"));
try std.testing.expect(has(buff.written(), "dry-run: would create the vault repo"));
try std.testing.expect(!gitz.exists(&fixt.ctxz, fixt.secr));
try std.testing.expectEqual(@as(usize, 0), mck.call.items.len);
}
test "init live, first device: repo, remotes derived with -encr, PQ identity with ACL lock, recipients, then the human id.age step" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
var fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, false);
fixt.ctxz.ostg = .windows;
const idzz = try gitz.idzzPath(&fixt.ctxz);
const reci = try gitz.gitdFile(&fixt.ctxz, fixt.ctxz.conf.vaul_reci_name);
mck.rule = &.{ try fixz.rule(&fixt, &.{ "remote", "get-url" }, 2, ""), try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 1, ""), try fixz.rule(&fixt, &.{}, 0, ""), .{ .pref = &.{ "git", "remote", "get-url", "origin" }, .outz = "git@github.com:me/zz-base-home.git\n" }, .{ .pref = &.{ "git", "remote", "get-url", "mirr" }, .code = 2 }, .{ .pref = &.{ "git", "config", "--get" }, .code = 1 }, .{ .pref = &.{ "git", "init" } }, .{ .pref = &.{ "age-keygen", "-pq" }, .make = idzz, .mdat = "AGE-SECRET-KEY-PQ" }, .{ .pref = &.{ "age-keygen", "-y" }, .make = reci, .mdat = "age1pq1x\n" }, .{ .pref = &.{"icacls"} } };
try std.testing.expectEqual(exit.Code.drif, try secr.comm(&fixt.ctxz, &.{"init"}));
const outz = buff.written();
try std.testing.expect(has(outz, "bloc\tidag\thuman step: run  age -p -o"));
try std.testing.expect(has(outz, "no such remote in the main repo"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "remote add origin git@github.com:me/zz-base-home-encr.git"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "age-keygen -pq -o"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "fetch -q origin"));
var grnt: ?usize = null;
var lock: ?usize = null;
for (mck.call.items, 0..) |call, indx| { if (has(call, "/grant:r *S-1-3-4:F")) grnt = indx; if (has(call, "/inheritance:r")) lock = indx; }
try std.testing.expect(grnt.? < lock.?);
try std.testing.expectEqualStrings(gitz.CF.attr, fixz.fileGet(allo, try gitz.gitdFile(&fixt.ctxz, gitz.CF.attn)).?);
try std.testing.expect(gitz.exists(&fixt.ctxz, fixt.secr));
}
test "init live, vault remote missing: blocks on the fetch and never makes an identity" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, false);
var fetz = try fixz.rule(&fixt, &.{ "fetch", "-q", "origin" }, 128, "");
fetz.errz = "repository not found";
mck.rule = &.{ fetz, try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 1, ""), try fixz.rule(&fixt, &.{}, 0, ""), .{ .pref = &.{ "git", "remote", "get-url" }, .outz = "git@github.com:me/zz-base-home.git\n" }, .{ .pref = &.{ "git", "config", "--get" }, .code = 1 }, .{ .pref = &.{"git"} } };
try std.testing.expectEqual(exit.Code.bloc, try secr.comm(&fixt.ctxz, &.{"init"}));
try std.testing.expect(has(buff.written(), "cannot fetch origin: create the private repo zz-base-home-encr first"));
try std.testing.expect(has(buff.written(), "repository not found"));
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "age-keygen"));
try std.testing.expect(!gitz.exists(&fixt.ctxz, try gitz.idzzPath(&fixt.ctxz)));
try std.testing.expect(!gitz.exists(&fixt.ctxz, try gitz.gitdFile(&fixt.ctxz, gitz.CF.attn)));
}
test "init live, other device: id.age in the repo and no identity here = human decrypt step" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, false);
try std.Io.Dir.cwd().createDirPath(std.testing.io, try gitz.gitdFile(&fixt.ctxz, ".git"));
try fixz.fileSet(try gitz.gitdFile(&fixt.ctxz, fixt.ctxz.conf.vaul_idzz_name), fixz.AGEH);
mck.rule = &.{ try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 0, "h1\n"), try fixz.rule(&fixt, &.{}, 0, ""), .{ .pref = &.{"git"}, .code = 1 } };
try std.testing.expectEqual(exit.Code.bloc, try secr.comm(&fixt.ctxz, &.{"init"}));
try std.testing.expect(has(buff.written(), "human step: run  age -d -o"));
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "age-keygen"));
}
test "init live after the human step: identity locked (chmod 600), id.age + recipients committed and pushed to both remotes" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, true);
try fixz.fileSet(try gitz.gitdFile(&fixt.ctxz, fixt.ctxz.conf.vaul_idzz_name), fixz.AGEH);
mck.rule = &.{ try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 0, "h1\n"), try fixz.rule(&fixt, &.{ "status", "--porcelain" }, 0, "?? id.age\n"), try fixz.rule(&fixt, &.{"push"}, 0, ""), try fixz.rule(&fixt, &.{}, 0, ""), .{ .pref = &.{"git"}, .code = 1 }, .{ .pref = &.{"chmod"} } };
try std.testing.expectEqual(exit.Code.okay, try secr.comm(&fixt.ctxz, &.{"init"}));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "chmod 600"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "add -- id.age recipients.txt .gitattributes"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "commit -q -m secr init devb"));
try std.testing.expectEqual(@as(usize, 2), fixz.called(&mck, "push -q"));
try std.testing.expect(has(buff.written(), "okay\tpush mirr"));
}
test "lend is blocked; sync, pull, push and stat route to the vault and block without an identity" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, false);
try std.testing.expectEqual(exit.Code.bloc, try secr.comm(&fixt.ctxz, &.{ "lend", "--scope", "x" }));
for ([_][]const u8{ "sync", "pull", "push", "stat" }) |subc| try std.testing.expectEqual(exit.Code.bloc, try secr.comm(&fixt.ctxz, &.{subc}));
try std.testing.expect(has(buff.written(), "no vault identity"));
}
test "urlSuff derives the vault remote and leaves an already derived url alone" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
try std.testing.expectEqualStrings("https://github.com/me/zz-base-home-encr.git", (try docs.urlSuff(allo, "https://github.com/me/zz-base-home.git", "-encr")).?);
try std.testing.expectEqualStrings("git@gitlab.com:me/zz-base-home-encr.git", (try docs.urlSuff(allo, "git@gitlab.com:me/zz-base-home-encr.git", "-encr")).?);
try std.testing.expect((try docs.urlSuff(allo, "https://x/other.git", "-encr")) == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
