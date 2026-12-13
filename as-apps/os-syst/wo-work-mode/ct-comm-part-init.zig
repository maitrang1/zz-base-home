// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: wo-work-mode part init|stat: set up or join the data repo, report its state
// Flo: init: vault identity + recipients > git repo + remotes named after the main repo > join what the cloud has, else first commit + push | stat: remote tips, changed files, size, last sync
// I/O: data view Ctxz (+ the plain one for the vault repo path) > facts; init writes only with --live
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const vdsk = @import("ru-vaul-disk.zig");
const gitz = @import("ru-vaul-gitz.zig");
const disk = @import("ru-part-disk.zig");
const docs = @import("ct-comm-docs.zig");
const part = @import("ct-comm-part.zig");
const CF = .{ .suff = "-part", .keyz = [_][]const u8{ "user.name", "user.email", "core.sshCommand" } };
pub fn initRun(ctxz: *const cx.Ctxz, main: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !void {
if (!gitz.exists(ctxz, try gitz.idzzPath(ctxz))) { try facts.append(ctxz.allo, cx.mkfa("idzz", .bloc, "no vault identity on this device: run wo-work-mode secr init --live")); return; }
const reci = try std.fs.path.join(ctxz.allo, &.{ try gitz.gitdPath(main), main.conf.vaul_reci_name });
const keyz = std.Io.Dir.cwd().readFileAlloc(ctxz.iozz, reci, ctxz.allo, .limited(1 << 16)) catch { try facts.append(ctxz.allo, cx.mkfa("reci", .bloc, "no recipients file in the vault repo: run wo-work-mode secr init --live")); return; };
const gitd = try gitz.gitdPath(ctxz);
if (!ctxz.ladd.live) { try facts.append(ctxz.allo, cx.mkfa("init", .okay, try std.fmt.allocPrint(ctxz.allo, "dry-run: would set up the data repo {s}", .{gitd}))); return; }
if (!gitz.exists(ctxz, try gitz.gitdFile(ctxz, ".git"))) _ = (try ctxz.step(facts, "gitd", &.{ "git", "init", "-q", "-b", ctxz.conf.vaul_bran_main, gitd }, &.{})) orelse return;
if (!(try gitz.gitStep(ctxz, facts, "conf", &.{ "config", "core.autocrlf", "false" }))) return;
for (CF.keyz) |name| {
const got = (try ctxz.tool(&.{ "git", "config", "--get", name }, &.{})) orelse continue;
if (got.code != 0 or cx.trim(got.outz).len == 0) continue;
if (!(try gitz.gitStep(ctxz, facts, name, &.{ "config", name, cx.trim(got.outz) }))) return;
}
for (ctxz.conf.vaul_remo_list) |remo| {
const have = (try gitz.git(ctxz, &.{ "remote", "get-url", remo })) orelse return;
if (have.code == 0) continue;
const urlp = (try ctxz.tool(&.{ "git", "remote", "get-url", remo }, &.{})) orelse return;
if (urlp.code != 0) { try facts.append(ctxz.allo, cx.mkfa(remo, .drif, "no such remote in the main repo (run part init from inside it): skipped")); continue; }
const urld = (try docs.urlSuff(ctxz.allo, cx.trim(urlp.outz), CF.suff)) orelse { try facts.append(ctxz.allo, cx.mkfa(remo, .drif, "remote url has no repo name to derive from: skipped")); continue; };
if (!(try gitz.gitStep(ctxz, facts, try std.fmt.allocPrint(ctxz.allo, "remo {s}", .{remo}), &.{ "remote", "add", remo, urld }))) return;
}
if ((try gitz.revSha(ctxz, "HEAD")) != null) { try facts.append(ctxz.allo, cx.mkfa("init", .skip, "data repo already set up")); return; }
var seen: usize = 0;
for (ctxz.conf.vaul_remo_list) |remo| {
const fetz = (try gitz.git(ctxz, &.{ "fetch", "-q", remo })) orelse return;
if (fetz.code != 0) continue;
seen += 1;
const tip = (try gitz.revSha(ctxz, try gitz.tipRef(ctxz, remo))) orelse continue;
if (!(try gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", tip }))) return;
try facts.append(ctxz.allo, cx.mkfa("init", .okay, "joined the data repo from the cloud: next run part pull --live"));
return;
}
// offline is not "empty": a second history could never be merged with the first
if (seen == 0) { try facts.append(ctxz.allo, cx.mkfa("remo", .bloc, "no data remote reachable: create the private repo zz-base-part, check the network, rerun part init --live")); return; }
try vdsk.atomWrit(ctxz.allo, ctxz.iozz, try gitz.gitdFile(ctxz, gitz.CF.attn), gitz.CF.attr);
try vdsk.atomWrit(ctxz.allo, ctxz.iozz, try gitz.gitdFile(ctxz, ctxz.conf.vaul_reci_name), keyz);
if (!(try gitz.gitStep(ctxz, facts, "stag", &.{ "add", "--", ctxz.conf.vaul_reci_name, gitz.CF.attn }))) return;
if (!(try gitz.gitStep(ctxz, facts, "comm", &.{ "-c", "commit.gpgsign=false", "commit", "-q", "-m", try std.fmt.allocPrint(ctxz.allo, "part init {s}", .{ctxz.devi}) }))) return;
for (ctxz.conf.vaul_remo_list) |remo| {
const push = (try gitz.git(ctxz, &.{ "push", "-q", remo, try std.fmt.allocPrint(ctxz.allo, "HEAD:refs/heads/{s}", .{ctxz.conf.vaul_bran_main}) })) orelse return;
const name = try std.fmt.allocPrint(ctxz.allo, "push {s}", .{remo});
if (push.code != 0) try facts.append(ctxz.allo, cx.mkfa(name, .fail, try std.fmt.allocPrint(ctxz.allo, "create the private repo zz-base-part, then run part sync --live: {s}", .{cx.clip(cx.trim(push.errz))}))) else try facts.append(ctxz.allo, cx.mkfa(name, .okay, ""));
}
}
pub fn statRun(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !void {
const head = try gitz.revSha(ctxz, "HEAD");
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = try gitz.revSha(ctxz, try gitz.tipRef(ctxz, remo));
const name = try std.fmt.allocPrint(ctxz.allo, "remo {s}", .{remo});
if (tip == null or head == null) { try facts.append(ctxz.allo, cx.mkfa(name, .drif, "no remote tip yet: run part sync --live")); continue; }
const same = std.mem.eql(u8, tip.?, head.?);
try facts.append(ctxz.allo, cx.mkfa(name, if (same) .okay else .drif, if (same) "in step (last fetch)" else "differs: run part sync --live"));
}
const scnz = try disk.scan(ctxz.allo, ctxz.iozz, try ctxz.tenaRoot(), part.ruleOf(ctxz), (try part.keysOf(ctxz)).tmpd);
const base = try vdsk.baseRead(ctxz.allo, ctxz.iozz, try part.maniPath(ctxz));
var chgd: usize = 0;
for (scnz.items) |item| { const shaz = base.get(item.path) orelse { chgd += 1; continue; }; if (!std.mem.eql(u8, shaz, item.shaz)) chgd += 1; }
try facts.append(ctxz.allo, cx.mkfa("near", if (chgd > 0) .drif else .okay, try std.fmt.allocPrint(ctxz.allo, "{d} file(s), {d} changed since the last sync, {d} held", .{ scnz.items.len, chgd, scnz.hold.len })));
if (try gitz.sizeOver(ctxz)) |byts| try facts.append(ctxz.allo, cx.mkfa("size", .drif, try std.fmt.allocPrint(ctxz.allo, "data repo is {d} MB (over part_repo_maxz)", .{byts / (1024 * 1024)})));
if (ctxz.stamGet("part")) |stam| try facts.append(ctxz.allo, cx.mkfa("last", .okay, try std.fmt.allocPrint(ctxz.allo, "last sync {d} ({s})", .{ stam.when, stam.note }))) else try facts.append(ctxz.allo, cx.mkfa("last", .drif, "never synced on this device"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
