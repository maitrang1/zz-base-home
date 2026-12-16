// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: wo-work-mode part squa: squash the data repo history to one commit, or adopt a squash made on another device
// Flo: fetch (live) > tips > adopt a one-commit squash, else all in step + clean tree > commit-tree of the HEAD tree > push with lease to each remote > reset > heads check > reflog expire + gc | brake: a remote with no common commit stops sync
// I/O: data view Ctxz > facts; commits, force pushes and gc only with --live
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const gitz = @import("ru-vaul-gitz.zig");
const vfar = @import("ru-vaul-farz.zig");
fn tipOf(ctxz: *const cx.Ctxz, remo: []const u8) !?[]const u8 { return gitz.revSha(ctxz, try gitz.tipRef(ctxz, remo)); }
fn countOf(ctxz: *const cx.Ctxz, rev: []const u8) !usize {
const outp = (try gitz.git(ctxz, &.{ "rev-list", "--count", rev })) orelse return 0;
return if (outp.code == 0) std.fmt.parseInt(usize, cx.trim(outp.outz), 10) catch 0 else 0;
}
fn shortOf(shaz: []const u8) []const u8 { return shaz[0..@min(shaz.len, 12)]; }
fn say(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), stat: fcts.Stat, note: []const u8) !void { try facts.append(ctxz.allo, cx.mkfa("squa", stat, note)); }
pub fn brake(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !bool {
const head = (try gitz.revSha(ctxz, "HEAD")) orelse return false;
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = (try tipOf(ctxz, remo)) orelse continue;
if (try gitz.related(ctxz, head, tip)) continue;
try say(ctxz, facts, .bloc, try std.fmt.allocPrint(ctxz.allo, "remote {s} has a rewritten history (no common commit): run wo-work-mode part squa --live", .{remo}));
return true;
}
return false;
}
fn pushTo(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), remo: []const u8, tip: ?[]const u8, target: []const u8) !bool {
const refz = try std.fmt.allocPrint(ctxz.allo, "refs/heads/{s}", .{ctxz.conf.vaul_bran_main});
var args: std.ArrayList([]const u8) = .empty;
try args.appendSlice(ctxz.allo, &.{ "push", "-q" });
if (tip) |have| try args.append(ctxz.allo, try std.fmt.allocPrint(ctxz.allo, "--force-with-lease={s}:{s}", .{ refz, have }));
try args.appendSlice(ctxz.allo, &.{ remo, try std.fmt.allocPrint(ctxz.allo, "{s}:{s}", .{ target, refz }) });
return gitz.gitStep(ctxz, facts, try std.fmt.allocPrint(ctxz.allo, "push {s}", .{remo}), args.items);
}
fn makeCommit(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !?[]const u8 {
const tree = (try gitz.revSha(ctxz, "HEAD^{tree}")) orelse { try say(ctxz, facts, .fail, "cannot read the tree of HEAD"); return null; };
const outp = (try gitz.git(ctxz, &.{ "-c", "commit.gpgsign=false", "commit-tree", tree, "-m", try std.fmt.allocPrint(ctxz.allo, "part squa {s}", .{ctxz.devi}) })) orelse { try say(ctxz, facts, .bloc, "git absent"); return null; };
if (outp.code != 0 or cx.trim(outp.outz).len == 0) { try say(ctxz, facts, .fail, try std.fmt.allocPrint(ctxz.allo, "commit-tree failed: {s}", .{cx.clip(cx.trim(outp.errz))})); return null; }
return cx.trim(outp.outz);
}
pub fn squaRun(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !void {
if (ctxz.ladd.live and !(try vfar.fetchAll(ctxz, facts))) return;
const head = (try gitz.revSha(ctxz, "HEAD")) orelse { try say(ctxz, facts, .skip, "no commits yet: nothing to squash"); return; };
var tips: std.ArrayList(?[]const u8) = .empty;
var target: ?[]const u8 = null;
var seen: usize = 0;
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = try tipOf(ctxz, remo);
try tips.append(ctxz.allo, tip);
const have = tip orelse continue;
seen += 1;
if (try gitz.related(ctxz, head, have)) continue;
if (target != null and !std.mem.eql(u8, target.?, have)) { try say(ctxz, facts, .bloc, "the remotes hold two different squashed histories: pick one by hand"); return; }
target = have;
}
if (seen == 0) { try say(ctxz, facts, .bloc, "no data remote has a history: run part sync --live first"); return; }
const before = try countOf(ctxz, "HEAD");
if (target) |tgt| {
if ((try countOf(ctxz, tgt)) != 1) { try say(ctxz, facts, .bloc, "a remote history shares no commit with this device but is not a squash: stopped"); return; }
} else {
if (before < 2) { try say(ctxz, facts, .skip, "history is already one commit"); return; }
for (tips.items) |tip| { const have = tip orelse continue; if (!std.mem.eql(u8, have, head)) { try say(ctxz, facts, .bloc, "this device and the remotes differ: run part sync --live first, then squa"); return; } }
const dirt = (try gitz.git(ctxz, &.{ "status", "--porcelain" })) orelse return;
if (dirt.code != 0 or cx.trim(dirt.outz).len > 0) { try say(ctxz, facts, .bloc, "the data repo has uncommitted changes: run part sync --live first"); return; }
}
if (!ctxz.ladd.live) {
try say(ctxz, facts, .okay, if (target) |tgt| try std.fmt.allocPrint(ctxz.allo, "dry-run: would adopt the squashed history {s} and drop {d} local commit(s)", .{ shortOf(tgt), before }) else try std.fmt.allocPrint(ctxz.allo, "dry-run: would squash {d} commits into one and force-push every remote; then run part squa --live on every other device", .{before}));
return;
}
const newt = target orelse (try makeCommit(ctxz, facts)) orelse return;
for (ctxz.conf.vaul_remo_list, 0..) |remo, indx| {
const tip = tips.items[indx];
if (tip != null and std.mem.eql(u8, tip.?, newt)) continue;
if (!(try pushTo(ctxz, facts, remo, tip, newt))) return;
}
if (!(try gitz.gitStep(ctxz, facts, "rset", &.{ "reset", "-q", "--hard", newt }))) return;
if (!(try vfar.fetchAll(ctxz, facts))) return;
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = try tipOf(ctxz, remo);
if (tip == null or !std.mem.eql(u8, tip.?, newt)) { try facts.append(ctxz.allo, cx.mkfa(try std.fmt.allocPrint(ctxz.allo, "head {s}", .{remo}), .fail, "remote head differs from the squashed head: rerun part squa --live")); return; }
}
if (!(try gitz.gitStep(ctxz, facts, "expi", &.{ "reflog", "expire", "--expire=now", "--all" }))) return;
if (!(try gitz.gitStep(ctxz, facts, "gcol", &.{ "gc", "-q", "--prune=now" }))) return;
try say(ctxz, facts, .okay, try std.fmt.allocPrint(ctxz.allo, "{d} commit(s) are now 1 ({s}), heads verified; run part squa --live on every other device", .{ before, shortOf(newt) }));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
