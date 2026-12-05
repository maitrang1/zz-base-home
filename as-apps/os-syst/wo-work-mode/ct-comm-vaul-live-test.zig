// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for vault live paths: pull, clash, leak, bad key, push rejected, delete spread, brake
// Flo: scratch vault home + far bundle > mock git/age > run secr pull|sync --live > check files, losers, calls
// I/O: scratch dir under .zig-cache/tmp > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const vaul = @import("ct-comm-vaul.zig");
const mock = @import("te-mock-runn.zig");
const fixz = @import("te-vaul-fixt.zig");
const exit = @import("ct-exit-code.zig");
const disk = @import("ru-vaul-disk.zig");
fn farRules(fixt: *const fixz.Fixt, tar: []const u8, decr: u8, leak: u8, push: u8) ![]const mock.Rule {
const list = [_]mock.Rule{ try fixz.rule(fixt, &.{"fetch"}, 0, ""), try fixz.rule(fixt, &.{ "rev-parse", "--verify", "-q", "HEAD" }, 0, "h1\n"), try fixz.rule(fixt, &.{ "rev-parse", "--verify", "-q" }, 0, "h1\n"), try fixz.rule(fixt, &.{ "cat-file", "-e" }, 0, ""), try fixz.rule(fixt, &.{ "cat-file", "blob" }, 0, fixz.AGEH), .{ .pref = &.{ "age", "-d" }, .code = decr, .outz = tar, .errz = "no identity matched" }, try fixz.encRule(fixt), try fixz.rule(fixt, &.{"add"}, 0, ""), .{ .pref = &.{"gitleaks"}, .code = leak }, try fixz.rule(fixt, &.{"-c"}, 0, ""), try fixz.rule(fixt, &.{"push"}, push, ""), try fixz.rule(fixt, &.{"ls-remote"}, 0, "h1\trefs/heads/main\n"), try fixz.rule(fixt, &.{"count-objects"}, 0, "size: 0\n"), try fixz.rule(fixt, &.{"merge"}, 0, ""), try fixz.rule(fixt, &.{"reset"}, 0, "") };
return fixt.allo.dupe(mock.Rule, &list);
}
fn setup(allo: std.mem.Allocator, tmp: *const std.testing.TmpDir, buff: *std.Io.Writer.Allocating, mck: *mock.Mock) !fixz.Fixt {
const fixt = try fixz.init(allo, tmp, &buff.writer, mck, .{}, true, true);
try fixz.fileSet(try fixz.near(&fixt, "a.env"), "A1");
try fixz.fileSet(try fixz.near(&fixt, "c.json"), "LOCAL");
try fixz.baseSet(&fixt, &.{ .{ "a.env", "A1" }, .{ "c.json", "C0" } });
return fixt;
}
test "pull: restores a far-only file, updates an unchanged one, far wins a clash and the near loser is kept" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try setup(allo, &tmp, &buff, &mck);
const tar = try fixz.farTar(&fixt, &.{ .{ .path = "a.env", .mtim = 5, .data = "A2" }, .{ .path = "c.json", .mtim = 5, .data = "C2" }, .{ .path = "n/new.env", .mtim = 5, .data = "N1" } });
mck.rule = try farRules(&fixt, tar, 0, 0, 0);
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .pull, &.{}));
try std.testing.expectEqualStrings("A2", fixz.fileGet(allo, try fixz.near(&fixt, "a.env")).?);
try std.testing.expectEqualStrings("C2", fixz.fileGet(allo, try fixz.near(&fixt, "c.json")).?);
try std.testing.expectEqualStrings("N1", fixz.fileGet(allo, try fixz.near(&fixt, "n/new.env")).?);
try std.testing.expectEqualStrings("LOCAL", fixz.fileGet(allo, try fixz.trsh(&fixt, "c.json")).?);
try std.testing.expect(fixz.fileGet(allo, try fixz.near(&fixt, "zz-dele-auto/c.json")) == null);
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "push -q"));
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "commit"));
try std.testing.expectEqual(@as(u32, 3), (try fixz.baseGet(&fixt)).count());
}
test "sync clash, near newer: near stays, the far loser is saved, a new bundle is pushed, far-only file arrives after push" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try setup(allo, &tmp, &buff, &mck);
const tar = try fixz.farTar(&fixt, &.{ .{ .path = "a.env", .mtim = 5, .data = "A1" }, .{ .path = "c.json", .mtim = 1000, .data = "C2" }, .{ .path = "n.env", .mtim = 5, .data = "N1" } });
mck.rule = try farRules(&fixt, tar, 0, 0, 0);
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expectEqualStrings("LOCAL", fixz.fileGet(allo, try fixz.near(&fixt, "c.json")).?);
try std.testing.expectEqualStrings("C2", fixz.fileGet(allo, try fixz.trsh(&fixt, "c.json")).?);
try std.testing.expectEqualStrings("N1", fixz.fileGet(allo, try fixz.near(&fixt, "n.env")).?);
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "1 clash (near won 1, far won 0)") != null);
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "age -e"));
try std.testing.expectEqual(@as(u32, 3), (try fixz.baseGet(&fixt)).count());
}
test "leak in the vault repo: nothing committed, nothing pushed, work tree reset, device untouched" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try setup(allo, &tmp, &buff, &mck);
const tar = try fixz.farTar(&fixt, &.{ .{ .path = "a.env", .mtim = 5, .data = "A1" }, .{ .path = "c.json", .mtim = 5, .data = "C0" }, .{ .path = "n.env", .mtim = 5, .data = "N1" } });
mck.rule = try farRules(&fixt, tar, 0, 9, 0);
try std.testing.expectEqual(exit.Code.fail, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "LEAK in the vault repo") != null);
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "commit"));
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "push -q"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "reset -q --hard HEAD"));
try std.testing.expect(fixz.fileGet(allo, try fixz.near(&fixt, "n.env")) == null);
}
test "pull --only one file: other paths keep their base hash for the next full sync" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try setup(allo, &tmp, &buff, &mck);
const tar = try fixz.farTar(&fixt, &.{ .{ .path = "a.env", .mtim = 5, .data = "A2" }, .{ .path = "c.json", .mtim = 5, .data = "C2" } });
mck.rule = try farRules(&fixt, tar, 0, 0, 0);
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .pull, &.{ "--only", "a.env" }));
try std.testing.expectEqualStrings("A2", fixz.fileGet(allo, try fixz.near(&fixt, "a.env")).?);
try std.testing.expectEqualStrings("LOCAL", fixz.fileGet(allo, try fixz.near(&fixt, "c.json")).?);
const base = try fixz.baseGet(&fixt);
try std.testing.expectEqual(@as(u32, 2), base.count());
try std.testing.expectEqualStrings(try disk.shaHex(allo, "C0"), base.get("c.json").?);
}
test "wrong key: decrypt fails, stopped, nothing written" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try setup(allo, &tmp, &buff, &mck);
mck.rule = try farRules(&fixt, "", 1, 0, 0);
try std.testing.expectEqual(exit.Code.fail, try vaul.comm(&fixt.ctxz, .pull, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "wrong or lost key") != null);
try std.testing.expectEqualStrings("LOCAL", fixz.fileGet(allo, try fixz.near(&fixt, "c.json")).?);
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "commit"));
}
test "push rejected every try: retried vaul_tryz_maxz times, failed, near untouched, base kept" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try setup(allo, &tmp, &buff, &mck);
const tar = try fixz.farTar(&fixt, &.{ .{ .path = "a.env", .mtim = 5, .data = "A1" }, .{ .path = "c.json", .mtim = 1000, .data = "C2" }, .{ .path = "n.env", .mtim = 5, .data = "N1" } });
const rules = try farRules(&fixt, tar, 0, 0, 1);
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ &.{ try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q", try fixz.tipArg(&fixt, "origin") }, 0, "h0\n"), try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q", try fixz.tipArg(&fixt, "mirr") }, 0, "h0\n") }, rules });
try std.testing.expectEqual(exit.Code.fail, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expectEqual(@as(usize, 3), fixz.called(&mck, "push -q origin"));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "rejected 3 times, device untouched") != null);
try std.testing.expect(fixz.fileGet(allo, try fixz.near(&fixt, "n.env")) == null);
try std.testing.expect(fixz.fileGet(allo, try fixz.trsh(&fixt, "c.json")) == null);
const base = try fixz.baseGet(&fixt);
try std.testing.expectEqual(@as(u32, 2), base.count());
}
fn padSet(fixt: *const fixz.Fixt) !void { for ([_][]const u8{ "s1.env", "s2.env", "s3.env" }) |name| try fixz.fileSet(try fixz.near(fixt, name), "S"); }
test "deletes spread: gone here drops from the vault, delete beats a far edit (saved here), gone far moves the local copy aside" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, true);
try padSet(&fixt);
try fixz.fileSet(try fixz.near(&fixt, "keep.env"), "K");
try fixz.fileSet(try fixz.near(&fixt, "dir/new.env"), "N-EDITED");
try fixz.fileSet(try fixz.near(&fixt, "x.env"), "X-EDIT");
try fixz.baseSet(&fixt, &.{ .{ "keep.env", "K" }, .{ "dir/old.env", "N" }, .{ "gone.env", "G" }, .{ "x.env", "X0" }, .{ "s1.env", "S" }, .{ "s2.env", "S" }, .{ "s3.env", "S" } });
const tar = try fixz.farTar(&fixt, &.{ .{ .path = "keep.env", .mtim = 5, .data = "K" }, .{ .path = "dir/old.env", .mtim = 5, .data = "N" }, .{ .path = "gone.env", .mtim = 5, .data = "G2" }, .{ .path = "s1.env", .mtim = 5, .data = "S" }, .{ .path = "s2.env", .mtim = 5, .data = "S" }, .{ .path = "s3.env", .mtim = 5, .data = "S" } });
mck.rule = try farRules(&fixt, tar, 0, 0, 0);
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "1 to far, 0 to near, 0 clash (near won 0, far won 0), 0 move, 2 drop, 1 aside, 0 kept") != null);
try std.testing.expect(fixz.fileGet(allo, try fixz.near(&fixt, "dir/old.env")) == null);
try std.testing.expect(fixz.fileGet(allo, try fixz.near(&fixt, "gone.env")) == null);
try std.testing.expectEqualStrings("G2", fixz.fileGet(allo, try fixz.trsh(&fixt, "gone.env")).?);
try std.testing.expect(fixz.fileGet(allo, try fixz.near(&fixt, "x.env")) == null);
try std.testing.expectEqualStrings("X-EDIT", fixz.fileGet(allo, try fixz.trsh(&fixt, "x.env")).?);
try std.testing.expectEqualStrings("N-EDITED", fixz.fileGet(allo, try fixz.near(&fixt, "dir/new.env")).?);
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "age -e"));
const base = try fixz.baseGet(&fixt);
try std.testing.expect(base.contains("dir/new.env") and !base.contains("dir/old.env") and !base.contains("gone.env") and !base.contains("x.env"));
}
test "brake: too many deletes or an empty secr blocks before any write; --bigz lets it through" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, true);
try fixz.baseSet(&fixt, &.{ .{ "a.env", "A" }, .{ "b.env", "B" }, .{ "c.env", "C" } });
const tar = try fixz.farTar(&fixt, &.{ .{ .path = "a.env", .mtim = 5, .data = "A" }, .{ .path = "b.env", .mtim = 5, .data = "B" }, .{ .path = "c.env", .mtim = 5, .data = "C" } });
mck.rule = try farRules(&fixt, tar, 0, 0, 0);
try std.testing.expectEqual(exit.Code.bloc, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "secr is empty but the vault has 3 file(s)") != null);
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "age -e"));
try fixz.fileSet(try fixz.near(&fixt, "a.env"), "A");
buff.clearRetainingCapacity();
try std.testing.expectEqual(exit.Code.bloc, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "2 delete(s) of 3 file(s)") != null);
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "age -e"));
buff.clearRetainingCapacity();
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .sync, &.{"--bigz"}));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "age -e"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
