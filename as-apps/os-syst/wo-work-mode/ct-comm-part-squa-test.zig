// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for part squa: the brake, dry-run, refusals, a live squash, adopting a squash
// Flo: scratch vault home + mock git > fixed tips > run > check facts and the git calls made
// I/O: scratch dir under .zig-cache/tmp > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const squa = @import("ct-comm-part-squa.zig");
const fixt = @import("te-vaul-fixt.zig");
const fcts = @import("ob-fact-rept.zig");
const cfgz = @import("cf-conf-load.zig");
const mock = @import("te-mock-runn.zig");
const HEAD = "aaaa\n";
const NEWT = "dddd\n";
fn squaConf() cfgz.Conf { var cfg: cfgz.Conf = .{}; cfg.vaul_gitd_name = cfg.part_gitd_name; cfg.vaul_remo_list = cfg.part_remo_list; cfg.vaul_bran_main = cfg.part_bran_main; return cfg; }
fn tipRule(fx: *const fixt.Fixt, remo: []const u8, outz: []const u8, wait: []const u8) !mock.Rule {
var rule = try fixt.rule(fx, &.{ "rev-parse", "--verify", "-q", try std.fmt.allocPrint(fx.allo, "refs/remotes/{s}/main", .{remo}) }, 0, outz);
rule.wait = wait;
return rule;
}
fn baseRules(fx: *const fixt.Fixt, origin: []const u8, mirr: []const u8) ![]const mock.Rule {
return fx.allo.dupe(mock.Rule, &.{ try fixt.rule(fx, &.{ "fetch", "-q" }, 0, ""), try fixt.rule(fx, &.{ "rev-parse", "--verify", "-q", "HEAD" }, 0, HEAD), try tipRule(fx, "origin", origin, ""), try tipRule(fx, "mirr", mirr, "") });
}
fn lastOf(facts: *const std.ArrayList(fcts.Fact)) fcts.Fact { return facts.items[facts.items.len - 1]; }
test "brake: a remote with no common commit stops sync, a related one does not" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var buff: std.Io.Writer.Allocating = .init(allo);
var mck: mock.Mock = .{ .rule = &.{} };
const fx = try fixt.init(allo, &tmp, &buff.writer, &mck, squaConf(), true, true);
var facts: std.ArrayList(fcts.Fact) = .empty;
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ &.{try fixt.rule(&fx, &.{"merge-base"}, 1, "")}, try baseRules(&fx, "bbbb\n", HEAD) });
try std.testing.expect(try squa.brake(&fx.ctxz, &facts));
try std.testing.expectEqualStrings("squa", facts.items[0].name);
try std.testing.expectEqual(fcts.Stat.bloc, facts.items[0].stat);
facts.clearRetainingCapacity();
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ &.{try fixt.rule(&fx, &.{"merge-base"}, 0, "cccc\n")}, try baseRules(&fx, "bbbb\n", HEAD) });
try std.testing.expect(!(try squa.brake(&fx.ctxz, &facts)));
try std.testing.expectEqual(@as(usize, 0), facts.items.len);
}
test "dry-run says what it would do and pushes nothing" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var buff: std.Io.Writer.Allocating = .init(allo);
var mck: mock.Mock = .{ .rule = &.{} };
const fx = try fixt.init(allo, &tmp, &buff.writer, &mck, squaConf(), false, true);
const tail = [_]mock.Rule{ try fixt.rule(&fx, &.{"merge-base"}, 0, HEAD), try fixt.rule(&fx, &.{ "rev-list", "--count" }, 0, "140\n"), try fixt.rule(&fx, &.{ "status", "--porcelain" }, 0, "") };
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ try baseRules(&fx, HEAD, HEAD), &tail });
var facts: std.ArrayList(fcts.Fact) = .empty;
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expectEqual(fcts.Stat.okay, facts.items[0].stat);
try std.testing.expect(std.mem.indexOf(u8, facts.items[0].note, "would squash 140") != null);
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, " push "));
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, " fetch "));
}
test "refuses when out of step, with a dirty tree, or with one commit only" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var buff: std.Io.Writer.Allocating = .init(allo);
var mck: mock.Mock = .{ .rule = &.{} };
const fx = try fixt.init(allo, &tmp, &buff.writer, &mck, squaConf(), true, true);
const dirty = [_]mock.Rule{ try fixt.rule(&fx, &.{"merge-base"}, 0, HEAD), try fixt.rule(&fx, &.{ "rev-list", "--count" }, 0, "140\n"), try fixt.rule(&fx, &.{ "status", "--porcelain" }, 0, " M bund\n") };
var facts: std.ArrayList(fcts.Fact) = .empty;
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ try baseRules(&fx, "bbbb\n", HEAD), &dirty });
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expectEqual(fcts.Stat.bloc, lastOf(&facts).stat);
try std.testing.expect(std.mem.indexOf(u8, lastOf(&facts).note, "differ") != null);
facts.clearRetainingCapacity();
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ try baseRules(&fx, HEAD, HEAD), &dirty });
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expect(std.mem.indexOf(u8, lastOf(&facts).note, "uncommitted") != null);
facts.clearRetainingCapacity();
const one = [_]mock.Rule{ try fixt.rule(&fx, &.{"merge-base"}, 0, HEAD), try fixt.rule(&fx, &.{ "rev-list", "--count" }, 0, "1\n") };
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ try baseRules(&fx, HEAD, HEAD), &one });
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expectEqual(fcts.Stat.skip, lastOf(&facts).stat);
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, " push "));
}
test "live squash: one commit, lease push to both remotes, reset, reflog expire, gc, heads verified" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var buff: std.Io.Writer.Allocating = .init(allo);
var mck: mock.Mock = .{ .rule = &.{} };
const fx = try fixt.init(allo, &tmp, &buff.writer, &mck, squaConf(), true, true);
const after = [_]mock.Rule{ try tipRule(&fx, "origin", NEWT, "reset -q --hard dddd"), try tipRule(&fx, "mirr", NEWT, "reset -q --hard dddd") };
const tail = [_]mock.Rule{ try fixt.rule(&fx, &.{"merge-base"}, 0, HEAD), try fixt.rule(&fx, &.{ "rev-list", "--count" }, 0, "140\n"), try fixt.rule(&fx, &.{ "status", "--porcelain" }, 0, ""), try fixt.rule(&fx, &.{ "rev-parse", "--verify", "-q", "HEAD^{tree}" }, 0, "tttt\n"), try fixt.rule(&fx, &.{ "-c", "commit.gpgsign=false", "commit-tree" }, 0, NEWT), try fixt.rule(&fx, &.{ "push", "-q" }, 0, ""), try fixt.rule(&fx, &.{ "reset", "-q", "--hard" }, 0, ""), try fixt.rule(&fx, &.{ "reflog", "expire" }, 0, ""), try fixt.rule(&fx, &.{ "gc", "-q" }, 0, "") };
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ &after, try baseRules(&fx, HEAD, HEAD), &tail });
var facts: std.ArrayList(fcts.Fact) = .empty;
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expectEqual(fcts.Stat.okay, lastOf(&facts).stat);
try std.testing.expectEqual(@as(usize, 2), fixt.called(&mck, "--force-with-lease=refs/heads/main:aaaa"));
try std.testing.expectEqual(@as(usize, 1), fixt.called(&mck, "reset -q --hard dddd"));
try std.testing.expectEqual(@as(usize, 1), fixt.called(&mck, "reflog expire --expire=now --all"));
try std.testing.expectEqual(@as(usize, 1), fixt.called(&mck, "gc -q --prune=now"));
}
test "a push that fails stops before the reset and the gc" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var buff: std.Io.Writer.Allocating = .init(allo);
var mck: mock.Mock = .{ .rule = &.{} };
const fx = try fixt.init(allo, &tmp, &buff.writer, &mck, squaConf(), true, true);
const tail = [_]mock.Rule{ try fixt.rule(&fx, &.{"merge-base"}, 0, HEAD), try fixt.rule(&fx, &.{ "rev-list", "--count" }, 0, "140\n"), try fixt.rule(&fx, &.{ "status", "--porcelain" }, 0, ""), try fixt.rule(&fx, &.{ "rev-parse", "--verify", "-q", "HEAD^{tree}" }, 0, "tttt\n"), try fixt.rule(&fx, &.{ "-c", "commit.gpgsign=false", "commit-tree" }, 0, NEWT), try fixt.rule(&fx, &.{ "push", "-q" }, 1, "") };
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ try baseRules(&fx, HEAD, HEAD), &tail });
var facts: std.ArrayList(fcts.Fact) = .empty;
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expectEqual(fcts.Stat.fail, lastOf(&facts).stat);
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, "reset -q --hard"));
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, " gc "));
}
test "adopt: a one-commit squash on a remote is taken, the lagging remote is lease-pushed" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var buff: std.Io.Writer.Allocating = .init(allo);
var mck: mock.Mock = .{ .rule = &.{} };
const fx = try fixt.init(allo, &tmp, &buff.writer, &mck, squaConf(), true, true);
const after = [_]mock.Rule{ try tipRule(&fx, "mirr", NEWT, "reset -q --hard dddd") };
const tail = [_]mock.Rule{ try fixt.rule(&fx, &.{ "merge-base", "aaaa", "dddd" }, 1, ""), try fixt.rule(&fx, &.{"merge-base"}, 0, HEAD), try fixt.rule(&fx, &.{ "rev-list", "--count", "dddd" }, 0, "1\n"), try fixt.rule(&fx, &.{ "rev-list", "--count" }, 0, "140\n"), try fixt.rule(&fx, &.{ "push", "-q" }, 0, ""), try fixt.rule(&fx, &.{ "reset", "-q", "--hard" }, 0, ""), try fixt.rule(&fx, &.{ "reflog", "expire" }, 0, ""), try fixt.rule(&fx, &.{ "gc", "-q" }, 0, "") };
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ &after, try baseRules(&fx, NEWT, HEAD), &tail });
var facts: std.ArrayList(fcts.Fact) = .empty;
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expectEqual(fcts.Stat.okay, lastOf(&facts).stat);
try std.testing.expectEqual(@as(usize, 1), fixt.called(&mck, "--force-with-lease=refs/heads/main:aaaa"));
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, "commit-tree"));
try std.testing.expectEqual(@as(usize, 1), fixt.called(&mck, "reset -q --hard dddd"));
}
test "adopt refuses an unrelated history that is not a single squash commit" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
var buff: std.Io.Writer.Allocating = .init(allo);
var mck: mock.Mock = .{ .rule = &.{} };
const fx = try fixt.init(allo, &tmp, &buff.writer, &mck, squaConf(), true, true);
const tail = [_]mock.Rule{ try fixt.rule(&fx, &.{ "merge-base", "aaaa", "dddd" }, 1, ""), try fixt.rule(&fx, &.{"merge-base"}, 0, HEAD), try fixt.rule(&fx, &.{ "rev-list", "--count" }, 0, "7\n") };
mck.rule = try std.mem.concat(allo, mock.Rule, &.{ try baseRules(&fx, NEWT, HEAD), &tail });
var facts: std.ArrayList(fcts.Fact) = .empty;
try squa.squaRun(&fx.ctxz, &facts);
try std.testing.expectEqual(fcts.Stat.bloc, lastOf(&facts).stat);
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, " push "));
try std.testing.expectEqual(@as(usize, 0), fixt.called(&mck, "reset -q --hard"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
