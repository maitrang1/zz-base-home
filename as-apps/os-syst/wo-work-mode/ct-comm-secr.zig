// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: wo-work-mode secr: secret dir, vault setup, vault sync
// Flo: init: secret dir > vault repo (git, remotes from the main repo, .gitattributes) > identity (new PQ key, or the human decrypts id.age) > lock it (icacls / chmod 600, every run) > recipients > human writes id.age > commit + push | sync|pull|push|stat > ct-comm-vaul | lend blocked
// I/O: Ctxz + init|lend|sync|pull|push|stat > facts, exit 0 ok / 1 failed / 2 usage / 3 drift / 4 blocked. Never reads or prints a secret value
// ===================================================================
const std = @import("std");
const builtin = @import("builtin");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const exit = @import("ct-exit-code.zig");
const gitz = @import("ru-vaul-gitz.zig");
const vaul = @import("ct-comm-vaul.zig");
const docs = @import("ct-comm-docs.zig");
const perm: std.Io.Dir.Permissions = if (builtin.os.tag == .windows) .default_dir else @enumFromInt(0o700);
const CF = .{ .suff = "-encr", .ownr = "*S-1-3-4:F", .mode = "600", .keyz = [_][]const u8{ "user.name", "user.email", "core.sshCommand" } };
fn initDirz(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !void {
const dirz = try std.fs.path.join(ctxz.allo, &.{ ctxz.home, ctxz.conf.secr_home_loca });
if (std.Io.Dir.cwd().statFile(ctxz.iozz, dirz, .{})) |_| { try facts.append(ctxz.allo, cx.mkfa("init", .skip, try std.fmt.allocPrint(ctxz.allo, "exists: {s}", .{dirz}))); return; } else |_| {}
if (!ctxz.ladd.live) { try facts.append(ctxz.allo, cx.mkfa("init", .okay, try std.fmt.allocPrint(ctxz.allo, "dry-run: would create {s}", .{dirz}))); return; }
_ = try std.Io.Dir.cwd().createDirPathStatus(ctxz.iozz, dirz, perm);
try facts.append(ctxz.allo, cx.mkfa("init", .okay, try std.fmt.allocPrint(ctxz.allo, "created {s}", .{dirz})));
}
fn initGitd(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !bool {
const gitd = try gitz.gitdPath(ctxz);
if (gitz.exists(ctxz, try gitz.gitdFile(ctxz, ".git"))) try facts.append(ctxz.allo, cx.mkfa("gitd", .skip, try std.fmt.allocPrint(ctxz.allo, "vault repo exists: {s}", .{gitd}))) else {
if (!ctxz.ladd.live) { try facts.append(ctxz.allo, cx.mkfa("gitd", .okay, try std.fmt.allocPrint(ctxz.allo, "dry-run: would create the vault repo {s} with {d} remote(s) derived from the main repo", .{ gitd, ctxz.conf.vaul_remo_list.len }))); return false; }
_ = (try ctxz.step(facts, "gitd", &.{ "git", "init", "-q", "-b", ctxz.conf.vaul_bran_main, gitd }, &.{})) orelse return false;
}
if (!ctxz.ladd.live) return true;
if (!(try gitz.gitStep(ctxz, facts, "conf", &.{ "config", "core.autocrlf", "false" }))) return false;
for (CF.keyz) |keyz| {
const got = (try ctxz.tool(&.{ "git", "config", "--get", keyz }, &.{})) orelse continue;
const valz = cx.trim(got.outz);
if (got.code != 0 or valz.len == 0) continue;
if (!(try gitz.gitStep(ctxz, facts, keyz, &.{ "config", keyz, valz }))) return false;
}
for (ctxz.conf.vaul_remo_list) |remo| {
const have = (try gitz.git(ctxz, &.{ "remote", "get-url", remo })) orelse return false;
if (have.code == 0) continue;
const urlp = (try ctxz.tool(&.{ "git", "remote", "get-url", remo }, &.{})) orelse return false;
if (urlp.code != 0) { try facts.append(ctxz.allo, cx.mkfa(remo, .drif, "no such remote in the main repo: skipped")); continue; }
const urld = (try docs.urlSuff(ctxz.allo, cx.trim(urlp.outz), CF.suff)) orelse { try facts.append(ctxz.allo, cx.mkfa(remo, .drif, "remote url has no repo name to derive from: skipped")); continue; };
if (!(try gitz.gitStep(ctxz, facts, try std.fmt.allocPrint(ctxz.allo, "remo {s}", .{remo}), &.{ "remote", "add", remo, urld }))) return false;
}
try std.Io.Dir.cwd().createDirPath(ctxz.iozz, gitd);
return true;
}
fn idzzLock(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), path: []const u8) !void {
if (ctxz.ostg != .windows) { _ = try ctxz.step(facts, "lock", &.{ "chmod", CF.mode, path }, &.{}); return; }
_ = (try ctxz.step(facts, "acl grant", &.{ "icacls", path, "/grant:r", CF.ownr }, &.{})) orelse return;
_ = try ctxz.step(facts, "acl lock", &.{ "icacls", path, "/inheritance:r" }, &.{});
}
fn pullFirst(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !bool {
if ((try gitz.revSha(ctxz, "HEAD")) != null) return true;
if (ctxz.conf.vaul_remo_list.len == 0) { try facts.append(ctxz.allo, cx.mkfa("remo", .bloc, "vaul_remo_list is empty")); return false; }
const frst = ctxz.conf.vaul_remo_list[0];
const fetz = (try gitz.git(ctxz, &.{ "fetch", "-q", frst })) orelse { try facts.append(ctxz.allo, cx.mkfa("fetz", .bloc, "git absent")); return false; };
if (fetz.code != 0) { try facts.append(ctxz.allo, cx.mkfa("fetz", .bloc, try std.fmt.allocPrint(ctxz.allo, "cannot fetch {s}: create the private repo zz-base-home-encr first; no new identity is made while the remote is unknown: {s}", .{ frst, cx.clip(cx.trim(fetz.errz)) }))); return false; }
const tip = (try gitz.revSha(ctxz, try gitz.tipRef(ctxz, frst))) orelse return true;
return gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", tip });
}
fn initIdzz(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !void {
const idzz = try gitz.idzzPath(ctxz);
const idag = try gitz.gitdFile(ctxz, ctxz.conf.vaul_idzz_name);
const reci = try gitz.gitdFile(ctxz, ctxz.conf.vaul_reci_name);
if (ctxz.ladd.live and !(try pullFirst(ctxz, facts))) return;
if (ctxz.ladd.live and !gitz.exists(ctxz, idag)) { const attr = try gitz.gitdFile(ctxz, gitz.CF.attn); if (!gitz.exists(ctxz, attr)) try std.Io.Dir.cwd().writeFile(ctxz.iozz, .{ .sub_path = attr, .data = gitz.CF.attr }); }
if (!gitz.exists(ctxz, idzz)) {
if (gitz.exists(ctxz, idag)) {
if (ctxz.ladd.live) { if (std.fs.path.dirname(idzz)) |parn| try std.Io.Dir.cwd().createDirPath(ctxz.iozz, parn); }
try facts.append(ctxz.allo, cx.mkfa("idzz", .bloc, try std.fmt.allocPrint(ctxz.allo, "human step: run  age -d -o \"{s}\" \"{s}\"  (paper passphrase), then rerun secr init --live", .{ idzz, idag })));
return;
}
if (!ctxz.ladd.live) { try facts.append(ctxz.allo, cx.mkfa("idzz", .okay, try std.fmt.allocPrint(ctxz.allo, "dry-run: would make a post-quantum identity {s}", .{idzz}))); return; }
if (std.fs.path.dirname(idzz)) |parn| try std.Io.Dir.cwd().createDirPath(ctxz.iozz, parn);
_ = (try ctxz.step(facts, "idzz", &.{ "age-keygen", "-pq", "-o", idzz }, &.{})) orelse return;
} else try facts.append(ctxz.allo, cx.mkfa("idzz", .skip, "vault identity exists"));
if (!ctxz.ladd.live) return;
try idzzLock(ctxz, facts, idzz);
if (!gitz.exists(ctxz, reci)) { _ = (try ctxz.step(facts, "reci", &.{ "age-keygen", "-y", "-o", reci, idzz }, &.{})) orelse return; }
if (!gitz.exists(ctxz, idag)) { try facts.append(ctxz.allo, cx.mkfa("idag", .bloc, try std.fmt.allocPrint(ctxz.allo, "human step: run  age -p -o \"{s}\" \"{s}\"  (new paper passphrase, 16+ chars, write it on paper), then rerun secr init --live", .{ idag, idzz }))); return; }
if (!gitz.headOkay(ctxz, idag)) { try facts.append(ctxz.allo, cx.mkfa("idag", .fail, "id.age lacks the age header: not committed")); return; }
const stat = (try gitz.git(ctxz, &.{ "status", "--porcelain", "--", ctxz.conf.vaul_idzz_name, ctxz.conf.vaul_reci_name, gitz.CF.attn })) orelse return;
if (cx.trim(stat.outz).len == 0) { try facts.append(ctxz.allo, cx.mkfa("comm", .skip, "vault repo already holds id.age + recipients")); return; }
if (!(try gitz.gitStep(ctxz, facts, "stag", &.{ "add", "--", ctxz.conf.vaul_idzz_name, ctxz.conf.vaul_reci_name, gitz.CF.attn }))) return;
if (!(try gitz.gitStep(ctxz, facts, "comm", &.{ "-c", "commit.gpgsign=false", "commit", "-q", "-m", try std.fmt.allocPrint(ctxz.allo, "secr init {s}", .{ctxz.devi}) }))) return;
for (ctxz.conf.vaul_remo_list) |remo| {
const push = (try gitz.git(ctxz, &.{ "push", "-q", remo, try std.fmt.allocPrint(ctxz.allo, "HEAD:refs/heads/{s}", .{ctxz.conf.vaul_bran_main}) })) orelse return;
if (push.code != 0) try facts.append(ctxz.allo, cx.mkfa(try std.fmt.allocPrint(ctxz.allo, "push {s}", .{remo}), .fail, try std.fmt.allocPrint(ctxz.allo, "create the private repo zz-base-home-encr, then rerun: {s}", .{cx.clip(cx.trim(push.errz))}))) else try facts.append(ctxz.allo, cx.mkfa(try std.fmt.allocPrint(ctxz.allo, "push {s}", .{remo}), .okay, ""));
}
}
fn initRun(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !void {
try initDirz(ctxz, facts);
if (!(try initGitd(ctxz, facts))) return;
try initIdzz(ctxz, facts);
}
pub fn comm(ctxz: *const cx.Ctxz, args: []const []const u8) !exit.Code {
if (args.len == 0) return exit.Erro.Usag;
const subc = args[0];
if (std.mem.eql(u8, subc, "sync")) return vaul.comm(ctxz, .sync, args[1..]);
if (std.mem.eql(u8, subc, "pull")) return vaul.comm(ctxz, .pull, args[1..]);
if (std.mem.eql(u8, subc, "push")) return vaul.comm(ctxz, .push, args[1..]);
if (std.mem.eql(u8, subc, "stat")) { if (args.len != 1) return exit.Erro.Usag; return vaul.statRun(ctxz); }
var facts: std.ArrayList(fcts.Fact) = .empty;
if (std.mem.eql(u8, subc, "init")) try initRun(ctxz, &facts) else if (std.mem.eql(u8, subc, "lend")) try facts.append(ctxz.allo, cx.mkfa("lend", .bloc, "lend (tmpfs, ttl) is not built yet; use secr sync to share secrets between devices")) else return exit.Erro.Usag;
return ctxz.emit(facts.items);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
