// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the vault plan: every table row, clash, rename, delete spread, tombstone
// Flo: build near/far/base > plan per mode > check each act kind
// I/O: in-memory items > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\wo-work-mode\build.zig
// ===================================================================
const std = @import("std");
const plan = @import("ru-vaul-plan.zig");
const SHA_A: []const u8 = &@as([64]u8, @splat('a'));
const SHA_B: []const u8 = &@as([64]u8, @splat('b'));
const SHA_C: []const u8 = &@as([64]u8, @splat('c'));
fn itm(path: []const u8, shaz: []const u8, mtim: i64) plan.Item { return .{ .path = path, .shaz = shaz, .mtim = mtim, .size = 10 }; }
fn kindOf(acts: []const plan.Act, path: []const u8) ?plan.Kind { for (acts) |act| { if (std.mem.eql(u8, act.path, path)) return act.kind; } return null; }
fn run(allo: std.mem.Allocator, near: []const plan.Item, far: []const plan.Item, base: []const [2][]const u8, tombs: []const plan.Tomb, mode: plan.Mode) !plan.Plan {
var mapz = std.StringHashMap([]const u8).init(allo);
for (base) |pair| try mapz.put(pair[0], pair[1]);
const heap = try allo.create(std.StringHashMap([]const u8));
heap.* = mapz;
return plan.plan(allo, .{ .near = near, .far = far, .base = heap, .tombs = tombs, .mode = mode, .tiez = 120, .minz = 1 });
}
test "sync: every row of the per-file table" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const plnz = try run(allo, &.{ itm("same", SHA_A, 1), itm("nonly", SHA_A, 1), itm("farchg", SHA_A, 1), itm("nearchg", SHA_B, 1) }, &.{ itm("same", SHA_A, 1), itm("fonly", SHA_A, 1), itm("farchg", SHA_B, 1), itm("nearchg", SHA_A, 1) }, &.{ .{ "farchg", SHA_A }, .{ "nearchg", SHA_A }, .{ "gone", SHA_C } }, &.{}, .sync);
try std.testing.expectEqual(plan.Kind.same, kindOf(plnz.acts, "same").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(plnz.acts, "nonly").?);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(plnz.acts, "fonly").?);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(plnz.acts, "farchg").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(plnz.acts, "nearchg").?);
try std.testing.expectEqual(plan.Kind.gone, kindOf(plnz.acts, "gone").?);
try std.testing.expectEqualStrings("farchg", plnz.acts[0].path);
}
test "pull and push columns skip the other side" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const near = [_]plan.Item{ itm("nonly", SHA_A, 1), itm("farchg", SHA_A, 1), itm("nearchg", SHA_B, 1), itm("clash", SHA_B, 1) };
const far = [_]plan.Item{ itm("fonly", SHA_A, 1), itm("farchg", SHA_B, 1), itm("nearchg", SHA_A, 1), itm("clash", SHA_C, 9999) };
const base = [_][2][]const u8{ .{ "farchg", SHA_A }, .{ "nearchg", SHA_A }, .{ "clash", SHA_A } };
const pull = try run(allo, &near, &far, &base, &.{}, .pull);
try std.testing.expect(kindOf(pull.acts, "nonly") == null);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(pull.acts, "fonly").?);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(pull.acts, "farchg").?);
try std.testing.expect(kindOf(pull.acts, "nearchg") == null);
try std.testing.expectEqual(plan.Kind.wonfar, kindOf(pull.acts, "clash").?);
const push = try run(allo, &near, &far, &base, &.{}, .push);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(push.acts, "nonly").?);
try std.testing.expect(kindOf(push.acts, "fonly") == null);
try std.testing.expect(kindOf(push.acts, "farchg") == null);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(push.acts, "nearchg").?);
try std.testing.expectEqual(plan.Kind.wonnear, kindOf(push.acts, "clash").?);
}
test "sync clash: newer edit wins; a tie inside 120 s, no base or an unknown time goes to far" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const plnz = try run(allo, &.{ itm("newn", SHA_A, 5000), itm("newf", SHA_A, 1000), itm("tie", SHA_A, 1100), itm("nobase", SHA_A, 9000), itm("zero", SHA_A, 0) }, &.{ itm("newn", SHA_B, 1000), itm("newf", SHA_B, 5000), itm("tie", SHA_B, 1000), itm("nobase", SHA_B, 1000), itm("zero", SHA_B, 5) }, &.{ .{ "newn", SHA_C }, .{ "newf", SHA_C }, .{ "tie", SHA_C } }, &.{}, .sync);
try std.testing.expectEqual(plan.Kind.wonnear, kindOf(plnz.acts, "newn").?);
try std.testing.expectEqual(plan.Kind.wonfar, kindOf(plnz.acts, "newf").?);
try std.testing.expectEqual(plan.Kind.wonfar, kindOf(plnz.acts, "tie").?);
try std.testing.expectEqual(plan.Kind.wonnear, kindOf(plnz.acts, "nobase").?);
try std.testing.expectEqual(plan.Kind.wonfar, kindOf(plnz.acts, "zero").?);
}
test "rename with the same sha becomes one move and a tombstone; ambiguous or edited is a drop plus a new file, never both names" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const plnz = try run(allo, &.{itm("new.env", SHA_A, 1)}, &.{itm("old.env", SHA_A, 1)}, &.{.{ "old.env", SHA_A }}, &.{}, .sync);
try std.testing.expectEqual(@as(usize, 1), plnz.acts.len);
try std.testing.expectEqual(plan.Kind.move, plnz.acts[0].kind);
try std.testing.expectEqualStrings("old.env", plnz.acts[0].oldp);
try std.testing.expectEqual(@as(usize, 1), plnz.tombs.len);
try std.testing.expectEqualStrings("new.env", plnz.tombs[0].newp);
const twin = try run(allo, &.{ itm("n1", SHA_A, 1), itm("n2", SHA_A, 1) }, &.{itm("old", SHA_A, 1)}, &.{.{ "old", SHA_A }}, &.{}, .sync);
try std.testing.expectEqual(plan.Kind.drop, kindOf(twin.acts, "old").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(twin.acts, "n1").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(twin.acts, "n2").?);
try std.testing.expectEqual(@as(usize, 1), twin.tombs.len);
try std.testing.expectEqualStrings("old", twin.tombs[0].oldp);
try std.testing.expectEqualStrings("", twin.tombs[0].newp);
try std.testing.expectEqualStrings(SHA_A, twin.tombs[0].shaz);
const edit = try run(allo, &.{itm("new", SHA_B, 1)}, &.{itm("old", SHA_A, 1)}, &.{.{ "old", SHA_A }}, &.{}, .sync);
try std.testing.expectEqual(plan.Kind.drop, kindOf(edit.acts, "old").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(edit.acts, "new").?);
const pull = try run(allo, &.{itm("new", SHA_A, 1)}, &.{itm("old", SHA_A, 1)}, &.{.{ "old", SHA_A }}, &.{}, .pull);
try std.testing.expectEqual(@as(usize, 0), pull.tombs.len);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(pull.acts, "old").?);
}
test "delete spreads: gone here + agreed far = drop; gone far + agreed near = aside; never synced = restored" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const near = [_]plan.Item{ itm("keep", SHA_A, 1), itm("fgone", SHA_A, 1), itm("fgedit", SHA_B, 1), itm("newn", SHA_C, 1) };
const far = [_]plan.Item{ itm("keep", SHA_A, 1), itm("ngone", SHA_A, 1), itm("ngedit", SHA_C, 1), itm("newf", SHA_C, 1) };
const base = [_][2][]const u8{ .{ "keep", SHA_A }, .{ "fgone", SHA_A }, .{ "fgedit", SHA_A }, .{ "ngone", SHA_A }, .{ "ngedit", SHA_A } };
const sync = try run(allo, &near, &far, &base, &.{}, .sync);
try std.testing.expectEqual(plan.Kind.same, kindOf(sync.acts, "keep").?);
try std.testing.expectEqual(plan.Kind.aside, kindOf(sync.acts, "fgone").?);
try std.testing.expectEqual(plan.Kind.aside, kindOf(sync.acts, "fgedit").?);
try std.testing.expectEqual(plan.Kind.drop, kindOf(sync.acts, "ngone").?);
try std.testing.expectEqual(plan.Kind.dropwon, kindOf(sync.acts, "ngedit").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(sync.acts, "newn").?);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(sync.acts, "newf").?);
try std.testing.expectEqual(@as(usize, 2), sync.tombs.len);
const pull = try run(allo, &near, &far, &base, &.{}, .pull);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(pull.acts, "ngone").?);
try std.testing.expectEqual(plan.Kind.aside, kindOf(pull.acts, "fgone").?);
try std.testing.expect(kindOf(pull.acts, "newn") == null);
try std.testing.expectEqual(@as(usize, 0), pull.tombs.len);
const push = try run(allo, &near, &far, &base, &.{}, .push);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(push.acts, "fgone").?);
try std.testing.expectEqual(plan.Kind.drop, kindOf(push.acts, "ngone").?);
try std.testing.expect(kindOf(push.acts, "newf") == null);
}
test "tombstone: guards a lost base, delete beats an edit, a reused name is new, push never revives, missing is gone" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const tomb = [_]plan.Tomb{ .{ .shaz = SHA_A, .oldp = "old", .newp = "new" }, .{ .shaz = SHA_A, .oldp = "edit", .newp = "new2" }, .{ .shaz = SHA_A, .oldp = "miss", .newp = "new3" }, .{ .shaz = SHA_A, .oldp = "reuse", .newp = "" } };
const near = [_]plan.Item{ itm("old", SHA_A, 1), itm("edit", SHA_B, 1), itm("reuse", SHA_C, 1) };
const sync = try run(allo, &near, &.{itm("new", SHA_A, 1)}, &.{.{ "edit", SHA_A }}, &tomb, .sync);
try std.testing.expectEqual(plan.Kind.aside, kindOf(sync.acts, "old").?);
try std.testing.expectEqual(plan.Kind.aside, kindOf(sync.acts, "edit").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(sync.acts, "reuse").?);
try std.testing.expect(kindOf(sync.acts, "miss") == null);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(sync.acts, "new").?);
const push = try run(allo, &near, &.{itm("new", SHA_A, 1)}, &.{.{ "old", SHA_A }}, &tomb, .push);
try std.testing.expectEqual(plan.Kind.keep, kindOf(push.acts, "old").?);
try std.testing.expect(!plan.farWrite(kindOf(push.acts, "old").?));
}
test "renamed on two devices to two names: the vault's name wins, the local copy goes aside; an edited copy stays" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
const tomb = [_]plan.Tomb{.{ .shaz = SHA_A, .oldp = "x", .newp = "y" }};
const plnz = try run(allo, &.{ itm("z", SHA_A, 1), itm("w", SHA_B, 1) }, &.{itm("y", SHA_A, 1)}, &.{.{ "x", SHA_A }}, &tomb, .sync);
try std.testing.expectEqual(plan.Kind.aside, kindOf(plnz.acts, "z").?);
try std.testing.expectEqual(plan.Kind.tonear, kindOf(plnz.acts, "y").?);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(plnz.acts, "w").?);
try std.testing.expectEqual(plan.Kind.gone, kindOf(plnz.acts, "x").?);
const late = try run(allo, &.{itm("z", SHA_A, 1)}, &.{itm("y", SHA_A, 1)}, &.{}, &tomb, .sync);
try std.testing.expectEqual(plan.Kind.tofar, kindOf(late.acts, "z").?);
}
test "tombTidy keeps the last tombstone per path and drops paths that are live again" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var live = std.StringHashMap(void).init(allo);
try live.put("back", {});
const tombs = [_]plan.Tomb{ .{ .shaz = SHA_A, .oldp = "a", .newp = "b" }, .{ .shaz = SHA_B, .oldp = "back", .newp = "" }, .{ .shaz = SHA_C, .oldp = "a", .newp = "" } };
const tidy = try plan.tombTidy(allo, &tombs, &live);
try std.testing.expectEqual(@as(usize, 1), tidy.len);
try std.testing.expectEqualStrings(SHA_C, tidy[0].shaz);
}
test "write flags split near and far sides" {
try std.testing.expect(plan.nearWrite(.tonear) and plan.nearWrite(.wonfar) and plan.nearWrite(.aside));
try std.testing.expect(plan.farWrite(.tofar) and plan.farWrite(.wonnear) and plan.farWrite(.move) and plan.farWrite(.drop) and plan.farWrite(.dropwon));
try std.testing.expect(!plan.nearWrite(.same) and !plan.farWrite(.keep) and !plan.farWrite(.gone) and !plan.nearWrite(.drop));
try std.testing.expect(plan.isDele(.drop) and plan.isDele(.dropwon) and plan.isDele(.aside) and !plan.isDele(.move));
try std.testing.expectEqualStrings("clash-near-won", plan.kindName(.wonnear));
try std.testing.expectEqualStrings("drop-edit-saved", plan.kindName(.dropwon));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
