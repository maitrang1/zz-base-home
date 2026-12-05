// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for vault sync: ready checks, dry-run, big rail, first push, stat
// Flo: scratch vault home > mock git/age/gitleaks > run secr sync|stat > check facts, calls, files
// I/O: scratch dir under .zig-cache/tmp > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const vaul = @import("ct-comm-vaul.zig");
const mock = @import("te-mock-runn.zig");
const fixz = @import("te-vaul-fixt.zig");
const gitz = @import("ru-vaul-gitz.zig");
const exit = @import("ct-exit-code.zig");
test "not ready: no identity, then no vault repo, both blocked with the init hint" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, false);
try std.testing.expectEqual(exit.Code.bloc, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "no vault identity") != null);
try fixz.fileSet(try gitz.idzzPath(&fixt.ctxz), "k");
buff.clearRetainingCapacity();
try std.testing.expectEqual(exit.Code.bloc, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "no vault repo") != null);
try std.testing.expectEqual(@as(usize, 0), mck.call.items.len);
try std.testing.expectError(exit.Erro.Usag, vaul.comm(&fixt.ctxz, .sync, &.{"--bogus"}));
}
test "dry-run first sync: plans every file to far, no fetch, nothing written" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, false, true);
try fixz.fileSet(try fixz.near(&fixt, "a.env"), "A1");
try fixz.fileSet(try fixz.near(&fixt, "b/c.json"), "C1");
try fixz.fileSet(try fixz.near(&fixt, "gcloud/logs/x.log"), "skip");
mck.rule = &.{ try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q", "HEAD" }, 0, "h1\n"), try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 1, ""), try fixz.rule(&fixt, &.{ "cat-file", "-e" }, 1, "") };
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "would sync: 0 same, 2 to far, 0 to near") != null);
try std.testing.expectEqual(@as(usize, 0), fixz.called(&mck, "fetch"));
try std.testing.expectEqual(@as(u32, 0), (try fixz.baseGet(&fixt)).count());
}
test "big rail: over vaul_bigz_file blocks unless --bigz; --only narrows the plan" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{ .vaul_bigz_file = 1 }, false, true);
try fixz.fileSet(try fixz.near(&fixt, "a.env"), "A1");
try fixz.fileSet(try fixz.near(&fixt, "b.env"), "B1");
mck.rule = &.{ try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q", "HEAD" }, 1, ""), try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 1, "") };
try std.testing.expectEqual(exit.Code.bloc, try vaul.comm(&fixt.ctxz, .sync, &.{}));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "rerun with --bigz") != null);
buff.clearRetainingCapacity();
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .sync, &.{"--bigz"}));
buff.clearRetainingCapacity();
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .push, &.{ "--only", "a.env" }));
try std.testing.expect(std.mem.indexOf(u8, buff.written(), "push: 0 same, 1 to far") != null);
}
test "live first sync: age bundle, gitleaks, commit, push both, verify heads, base written, temp tar blanked" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, true, true);
try fixz.fileSet(try fixz.near(&fixt, "a.env"), "A1");
try fixz.fileSet(try fixz.near(&fixt, "b/c.json"), "C1");
mck.rule = &.{ try fixz.rule(&fixt, &.{"fetch"}, 0, ""), try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q", "HEAD" }, 0, "h1\n"), try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 0, "h0\n"), try fixz.rule(&fixt, &.{ "merge-base", "--is-ancestor" }, 0, ""), try fixz.rule(&fixt, &.{ "cat-file", "-e" }, 1, ""), try fixz.encRule(&fixt), try fixz.rule(&fixt, &.{"add"}, 0, ""), .{ .pref = &.{"gitleaks"} }, try fixz.rule(&fixt, &.{"-c"}, 0, ""), try fixz.rule(&fixt, &.{"push"}, 0, ""), try fixz.rule(&fixt, &.{"ls-remote"}, 0, "h1\trefs/heads/main\n"), try fixz.rule(&fixt, &.{"count-objects"}, 0, "size: 1\nsize-pack: 2\n") };
try std.testing.expectEqual(exit.Code.okay, try vaul.comm(&fixt.ctxz, .sync, &.{}));
const outz = buff.written();
try std.testing.expect(std.mem.indexOf(u8, outz, "okay\tpush") != null);
try std.testing.expect(std.mem.indexOf(u8, outz, "okay\tsync\tsync: 0 same, 2 to far") != null);
try std.testing.expectEqual(@as(usize, 2), fixz.called(&mck, "fetch -q"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "age -e -R"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "gitleaks dir"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "commit -q -m secr devb"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "push -q origin HEAD:refs/heads/main"));
try std.testing.expectEqual(@as(usize, 1), fixz.called(&mck, "push -q mirr HEAD:refs/heads/main"));
const bund = fixz.fileGet(allo, try gitz.gitdFile(&fixt.ctxz, fixt.ctxz.conf.vaul_bund_name)) orelse return error.TestUnexpectedResult;
try std.testing.expect(std.mem.startsWith(u8, bund, gitz.CF.head));
try std.testing.expectEqual(@as(usize, 0), (fixz.fileGet(allo, try gitz.basePath(&fixt.ctxz, gitz.CF.ptar)) orelse return error.TestUnexpectedResult).len);
const base = try fixz.baseGet(&fixt);
try std.testing.expectEqual(@as(u32, 2), base.count());
try std.testing.expect(base.contains("b/c.json"));
}
test "stat: identity, remotes in step, changed files since the last sync, never synced" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var mck: mock.Mock = .{ .rule = &.{} };
var buff: std.Io.Writer.Allocating = .init(allo);
const fixt = try fixz.init(allo, &tmp, &buff.writer, &mck, .{}, false, true);
try fixz.fileSet(try fixz.near(&fixt, "a.env"), "A1");
try fixz.fileSet(try fixz.near(&fixt, "b.env"), "B1");
try fixz.baseSet(&fixt, &.{.{ "a.env", "A1" }});
mck.rule = &.{ try fixz.rule(&fixt, &.{ "rev-parse", "--verify", "-q" }, 0, "h1\n"), try fixz.rule(&fixt, &.{"count-objects"}, 0, "size: 0\n") };
try std.testing.expectEqual(exit.Code.drif, try vaul.statRun(&fixt.ctxz));
const outz = buff.written();
try std.testing.expect(std.mem.indexOf(u8, outz, "okay\tremo origin\tin step") != null);
try std.testing.expect(std.mem.indexOf(u8, outz, "2 file(s) in secr, 1 changed since the last sync, 0 held") != null);
try std.testing.expect(std.mem.indexOf(u8, outz, "never synced on this device") != null);
}
test "bundle round trip keeps a delete tombstone (empty new name) and a rename tombstone; unsafe names are dropped" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const SHA: []const u8 = &@as([64]u8, @splat('a'));
var files = std.StringHashMap(@import("ut-tarz-pack.zig").Entr).init(allo);
try files.put("k.env", .{ .path = "k.env", .mtim = 7, .data = "K" });
const tombs = [_]@import("ru-vaul-plan.zig").Tomb{ .{ .shaz = SHA, .oldp = "gone.env", .newp = "" }, .{ .shaz = SHA, .oldp = "a/old.env", .newp = "a/new.env" }, .{ .shaz = SHA, .oldp = "../bad", .newp = "" } };
const bund: gitz.Bund = .{ .files = files, .tombs = try allo.dupe(@import("ru-vaul-plan.zig").Tomb, &tombs) };
const back = try gitz.bundRead(allo, try gitz.bundMake(allo, &bund));
try std.testing.expectEqual(@as(u32, 1), back.files.count());
try std.testing.expectEqual(@as(usize, 2), back.tombs.len);
try std.testing.expectEqualStrings("gone.env", back.tombs[0].oldp);
try std.testing.expectEqualStrings("", back.tombs[0].newp);
try std.testing.expectEqualStrings("a/new.env", back.tombs[1].newp);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
