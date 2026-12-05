// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Vault far side: fetch, tips, merge, push, reset
// Flo: fetch each remote > far = new tips (folded newest-wins) or HEAD bundle > ff or ours-merge > new bundle > gitleaks > commit > push HEAD:main > ls-remote check | failed commit > reset the work tree to HEAD
// I/O: Ctxz + facts > Farz / Bund / bool; mergeTips true = ours-merge staged; farPush null = stop, false = rejected (retry)
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const plan = @import("ru-vaul-plan.zig");
const gitz = @import("ru-vaul-gitz.zig");
const CF = .{ .leak = "9", .code = 9 };
pub const Farz = struct { bund: gitz.Bund, newt: [][]const u8, head: ?[]const u8 };
pub fn fetchAll(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !bool {
for (ctxz.conf.vaul_remo_list) |remo| { if (!(try gitz.gitStep(ctxz, facts, try std.fmt.allocPrint(ctxz.allo, "fetz {s}", .{remo}), &.{ "fetch", "-q", remo }))) return false; }
return true;
}
pub fn farLoad(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !?Farz {
const head = try gitz.revSha(ctxz, "HEAD");
var newt: std.ArrayList([]const u8) = .empty;
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = (try gitz.revSha(ctxz, try gitz.tipRef(ctxz, remo))) orelse continue;
var dupe = false;
for (newt.items) |have| { if (std.mem.eql(u8, have, tip)) dupe = true; }
if (dupe) continue;
if (head) |hsha| { if (try gitz.isAnce(ctxz, tip, hsha)) continue; }
try newt.append(ctxz.allo, tip);
}
if (newt.items.len == 0) { const data = if (head != null) (try gitz.bundAt(ctxz, facts, "HEAD")) orelse return null else ""; return .{ .bund = try gitz.bundRead(ctxz.allo, data), .newt = &.{}, .head = head }; }
var bund = try gitz.bundRead(ctxz.allo, (try gitz.bundAt(ctxz, facts, newt.items[0])) orelse return null);
for (newt.items[1..]) |tip| {
const more = try gitz.bundRead(ctxz.allo, (try gitz.bundAt(ctxz, facts, tip)) orelse return null);
var mit = more.files.valueIterator();
while (mit.next()) |entr| { const have = bund.files.get(entr.path); if (have == null or entr.mtim > have.?.mtim) try bund.files.put(entr.path, entr.*); }
bund.tombs = try std.mem.concat(ctxz.allo, plan.Tomb, &.{ bund.tombs, more.tombs });
}
if (newt.items.len > 1) try facts.append(ctxz.allo, cx.mkfa("tips", .drif, "the vault remotes diverged: folded, newest file wins"));
return .{ .bund = bund, .newt = newt.items, .head = head };
}
pub fn ffwdOkay(ctxz: *const cx.Ctxz, farz: Farz) !bool { return farz.newt.len > 0 and (farz.head == null or try gitz.isAnce(ctxz, farz.head.?, farz.newt[0])); }
fn mergeTips(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), farz: Farz) !bool {
if (farz.newt.len == 0) return false;
var rest = farz.newt;
if (try ffwdOkay(ctxz, farz)) { if (!(try gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", farz.newt[0] }))) return error.MergeFail; rest = farz.newt[1..]; }
if (rest.len == 0) return false;
var args: std.ArrayList([]const u8) = .empty;
try args.appendSlice(ctxz.allo, &.{ "-c", "commit.gpgsign=false", "merge", "-s", "ours", "--no-ff", "--no-commit", "-q" });
try args.appendSlice(ctxz.allo, rest);
if (!(try gitz.gitStep(ctxz, facts, "merg", args.items))) return error.MergeFail;
return true;
}
pub fn farBuild(ctxz: *const cx.Ctxz, acts: []const plan.Act, tombs: []const plan.Tomb, oldf: *const gitz.Bund, near: *const std.StringHashMap(plan.Item), data: *const std.StringHashMap([]const u8)) !gitz.Bund {
var files = try oldf.files.clone();
for (acts) |act| {
if (!plan.farWrite(act.kind)) continue;
if (act.kind == .move) _ = files.remove(act.oldp);
if (act.kind == .drop or act.kind == .dropwon) { _ = files.remove(act.path); continue; }
const item = near.get(act.path) orelse continue;
try files.put(act.path, .{ .path = act.path, .mtim = item.mtim, .data = data.get(act.path).? });
}
return .{ .files = files, .tombs = try plan.tombTidy(ctxz.allo, try std.mem.concat(ctxz.allo, plan.Tomb, &.{ oldf.tombs, tombs }), &files) };
}
pub fn farPush(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), last: bool) !?bool {
const head = (try gitz.revSha(ctxz, "HEAD")) orelse return true;
var pshn: usize = 0;
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = try gitz.revSha(ctxz, try gitz.tipRef(ctxz, remo));
if (tip != null and std.mem.eql(u8, tip.?, head)) continue;
pshn += 1;
const push = (try gitz.git(ctxz, &.{ "push", "-q", remo, try std.fmt.allocPrint(ctxz.allo, "HEAD:refs/heads/{s}", .{ctxz.conf.vaul_bran_main}) })) orelse { try facts.append(ctxz.allo, cx.mkfa("push", .bloc, "git absent")); return null; };
if (push.code != 0) { if (last) try facts.append(ctxz.allo, cx.mkfa(try std.fmt.allocPrint(ctxz.allo, "push {s}", .{remo}), .fail, try std.fmt.allocPrint(ctxz.allo, "rejected {d} times, device untouched: {s}", .{ ctxz.conf.vaul_tryz_maxz, cx.clip(cx.trim(push.errz)) }))); return false; }
}
for (ctxz.conf.vaul_remo_list) |remo| {
const lsrm = (try gitz.git(ctxz, &.{ "ls-remote", remo, try std.fmt.allocPrint(ctxz.allo, "refs/heads/{s}", .{ctxz.conf.vaul_bran_main}) })) orelse return null;
if (lsrm.code != 0 or !std.mem.startsWith(u8, cx.trim(lsrm.outz), head)) { try facts.append(ctxz.allo, cx.mkfa(try std.fmt.allocPrint(ctxz.allo, "head {s}", .{remo}), .fail, "remote head differs from the local vault head after push: device untouched")); return null; }
}
try facts.append(ctxz.allo, cx.mkfa("push", .okay, if (pshn > 0) try std.fmt.allocPrint(ctxz.allo, "pushed to {d} remote(s), heads verified", .{pshn}) else "already in step, heads verified"));
return true;
}
pub fn farCommit(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), farz: Farz, newf: *const gitz.Bund, fchg: bool) !bool {
const ours = mergeTips(ctxz, facts, farz) catch |err| switch (err) { error.MergeFail => return false, else => return err };
if (fchg) { if (!(try gitz.encWrit(ctxz, facts, try gitz.bundMake(ctxz.allo, newf)))) return false; if (!(try gitz.gitStep(ctxz, facts, "stag", &.{ "add", "--", ctxz.conf.vaul_bund_name }))) return false; }
if (!fchg and !ours) return true;
const scnz = (try ctxz.tool(&.{ "gitleaks", "dir", "--redact", "--no-banner", "--exit-code", CF.leak, try gitz.gitdPath(ctxz) }, &.{})) orelse { try facts.append(ctxz.allo, cx.mkfa("scan", .bloc, "gitleaks absent: vault sync stopped, nothing committed")); return false; };
if (scnz.code != 0) { try facts.append(ctxz.allo, cx.mkfa("scan", .fail, if (scnz.code == CF.code) "LEAK in the vault repo: stopped, nothing committed" else "gitleaks failed: stopped, nothing committed")); return false; }
return gitz.gitStep(ctxz, facts, "comm", &.{ "-c", "commit.gpgsign=false", "commit", "-q", "-m", try std.fmt.allocPrint(ctxz.allo, "secr {s}", .{ctxz.devi}) });
}
pub fn treeReset(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !void {
if ((try gitz.revSha(ctxz, "HEAD")) == null) return;
if (try gitz.gitStep(ctxz, facts, "rset", &.{ "reset", "-q", "--hard", "HEAD" })) try facts.append(ctxz.allo, cx.mkfa("rset", .okay, "vault work tree reset to the last commit: nothing half-merged left"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
