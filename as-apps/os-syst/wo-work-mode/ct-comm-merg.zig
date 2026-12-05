// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Merge helpers for wo-work-mode docs and sync: one winner, one version
// Flo: unmerged files > both sides: newer edit wins (author date) | both gone: drop | edit vs delete: delete wins | renamed to 2 names: newer edit keeps its name, tie = remote | lone add: keep > loser saved under zz-dele-auto > commit
// I/O: Ctxz + git env > facts, true when every clash was resolved and committed
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const runm = @import("ru-cmdz-runn.zig");
pub const CF = .{ .futz = 300, .tras = "zz-dele-auto" };
const Rmap = std.StringHashMap([]const u8);
const Fixz = struct { ctxz: *const cx.Ctxz, envp: []const runm.Envp, envd: []const runm.Envp, dest: []const u8, top: []const u8 };
pub fn splitNul(allo: std.mem.Allocator, text: []const u8) ![]const []const u8 {
var outz: std.ArrayList([]const u8) = .empty;
var iter = std.mem.splitScalar(u8, text, 0);
while (iter.next()) |item| { if (item.len > 0) try outz.append(allo, item); }
return outz.items;
}
pub fn editTime(ctxz: *const cx.Ctxz, envp: []const runm.Envp, rev: []const u8, file: []const u8) i64 {
const outp = (ctxz.tool(&.{ "git", "log", "-1", "--format=%at", rev, "--", file }, envp) catch return 0) orelse return 0;
const valz = std.fmt.parseInt(i64, cx.trim(outp.outz), 10) catch return 0;
const nowz = ctxz.nowz();
return if (valz > nowz + CF.futz) nowz else valz;
}
pub fn hasFile(ctxz: *const cx.Ctxz, envp: []const runm.Envp, rev: []const u8, file: []const u8) bool {
const spec = std.fmt.allocPrint(ctxz.allo, "{s}:{s}", .{ rev, file }) catch return false;
const outp = (ctxz.tool(&.{ "git", "cat-file", "-e", spec }, envp) catch return false) orelse return false;
return outp.code == 0;
}
fn baseRev(ctxz: *const cx.Ctxz, envp: []const runm.Envp, refm: []const u8) ?[]const u8 {
const outp = (ctxz.tool(&.{ "git", "merge-base", "HEAD", refm }, envp) catch return null) orelse return null;
const sha = cx.trim(outp.outz);
return if (outp.code != 0 or sha.len == 0) null else sha;
}
fn renmMap(ctxz: *const cx.Ctxz, envp: []const runm.Envp, base: []const u8, rev: []const u8) !Rmap {
var mapz = Rmap.init(ctxz.allo);
const outp = (try ctxz.tool(&.{ "git", "diff", "-M", "--name-status", "-z", "--diff-filter=R", base, rev }, envp)) orelse return mapz;
if (outp.code != 0) return mapz;
const toks = try splitNul(ctxz.allo, outp.outz);
var indx: usize = 0;
while (indx + 2 < toks.len) : (indx += 3) { if (toks[indx][0] == 'R') try mapz.put(toks[indx + 2], toks[indx + 1]); }
return mapz;
}
fn copySave(fixz: Fixz, rev: []const u8, file: []const u8) !bool {
const saved = try std.fs.path.join(fixz.ctxz.allo, &.{ fixz.dest, file });
const rest = (try fixz.ctxz.tool(&.{ "git", "restore", "--source", rev, "--worktree", "--", saved }, fixz.envd)) orelse return false;
if (rest.code != 0) return false;
_ = std.Io.Dir.cwd().statFile(fixz.ctxz.iozz, saved, .{}) catch return false;
return true;
}
fn moveSave(fixz: Fixz, rev: []const u8, file: []const u8) !bool {
const full = try std.fs.path.join(fixz.ctxz.allo, &.{ fixz.top, file });
const saved = try std.fs.path.join(fixz.ctxz.allo, &.{ fixz.dest, file });
if (std.Io.Dir.cwd().statFile(fixz.ctxz.iozz, full, .{})) |_| {
if (std.fs.path.dirname(saved)) |dirz| try std.Io.Dir.cwd().createDirPath(fixz.ctxz.iozz, dirz);
std.Io.Dir.cwd().rename(full, std.Io.Dir.cwd(), saved, fixz.ctxz.iozz) catch return false;
return true;
} else |_| {}
return copySave(fixz, rev, file);
}
fn dropIdx(fixz: Fixz, file: []const u8) !bool {
const outp = (try fixz.ctxz.tool(&.{ "git", "rm", "--cached", "-q", "--ignore-unmatch", "--", try std.fs.path.join(fixz.ctxz.allo, &.{ fixz.top, file }) }, fixz.envp)) orelse return false;
return outp.code == 0;
}
fn takeSide(fixz: Fixz, ours: bool, file: []const u8) !bool {
const path = try std.fs.path.join(fixz.ctxz.allo, &.{ fixz.top, file });
const chk = (try fixz.ctxz.tool(&.{ "git", "checkout", if (ours) "--ours" else "--theirs", "--", path }, fixz.envp)) orelse return false;
if (chk.code != 0) return false;
const add = (try fixz.ctxz.tool(&.{ "git", "add", "-f", "--", path }, fixz.envp)) orelse return false;
return add.code == 0;
}
fn twinFind(file: []const u8, mine: *const Rmap, othr: *const Rmap, files: []const []const u8) ?[]const u8 {
const orig = mine.get(file) orelse return null;
for (files) |item| { if (std.mem.eql(u8, item, file)) continue; if (othr.get(item)) |from| { if (std.mem.eql(u8, from, orig)) return item; } }
return null;
}
pub fn deleBrake(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), envp: []const runm.Envp, dels: usize, bigz: bool) !bool {
if (dels == 0 or bigz) return false;
const outp = (try ctxz.tool(&.{ "git", "ls-files", "-z" }, envp)) orelse return false;
const totl = (try splitNul(ctxz.allo, outp.outz)).len;
if (dels <= ctxz.conf.sync_dele_file and dels * 100 <= ctxz.conf.sync_dele_pcnt * totl) return false;
try facts.append(ctxz.allo, cx.mkfa("brak", .bloc, try std.fmt.allocPrint(ctxz.allo, "{d} tracked file(s) gone of {d}, over {d} files or {d}%: nothing committed, review, then rerun with --bigz", .{ dels, totl, ctxz.conf.sync_dele_file, ctxz.conf.sync_dele_pcnt })));
return true;
}
pub fn mergeFix(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), envp: []const runm.Envp, gitd: []const u8, top: []const u8, refm: []const u8, tag: []const u8, stav: fcts.Stat) !bool {
const unm = (try ctxz.tool(&.{ "git", "diff", "--name-only", "--diff-filter=U", "-z" }, envp)) orelse return false;
const files = try splitNul(ctxz.allo, unm.outz);
if (files.len == 0) return false;
const stmp = try cx.stamTxt(ctxz.allo, ctxz.nowz());
const dest = try std.fs.path.join(ctxz.allo, &.{ top, CF.tras, try std.fmt.allocPrint(ctxz.allo, "_{s}-{s}", .{ tag, stmp }) });
try std.Io.Dir.cwd().createDirPath(ctxz.iozz, dest);
const envd = try ctxz.allo.alloc(runm.Envp, 2);
envd[0] = .{ "GIT_DIR", gitd };
envd[1] = .{ "GIT_WORK_TREE", dest };
const fixz: Fixz = .{ .ctxz = ctxz, .envp = envp, .envd = envd, .dest = dest, .top = top };
const base = baseRev(ctxz, envp, refm);
var ourz: ?Rmap = null;
var thrz: ?Rmap = null;
var done = std.StringHashMap(void).init(ctxz.allo);
var dels: usize = 0;
for (files) |file| {
if (done.contains(file)) continue;
const lok = hasFile(ctxz, envp, "HEAD", file);
const rok = hasFile(ctxz, envp, refm, file);
if (!lok and !rok) { if (!(try dropIdx(fixz, file))) return false; continue; }
if (lok and rok) {
const ours = editTime(ctxz, envp, "HEAD", file) > editTime(ctxz, envp, refm, file);
if (!(try copySave(fixz, if (ours) refm else "HEAD", file))) return false;
if (!(try takeSide(fixz, ours, file))) return false;
continue;
}
const rev = if (lok) "HEAD" else refm;
if (base != null and hasFile(ctxz, envp, base.?, file)) { if (!(try moveSave(fixz, rev, file)) or !(try dropIdx(fixz, file))) return false; dels += 1; continue; }
if (base) |bsha| {
if (ourz == null) { ourz = try renmMap(ctxz, envp, bsha, "HEAD"); thrz = try renmMap(ctxz, envp, bsha, refm); }
if (twinFind(file, if (lok) &ourz.? else &thrz.?, if (lok) &thrz.? else &ourz.?, files)) |twin| {
const ourp = if (lok) file else twin;
const thrp = if (lok) twin else file;
const ours = editTime(ctxz, envp, "HEAD", ourp) > editTime(ctxz, envp, refm, thrp);
const lose = if (ours) thrp else ourp;
if (!(try moveSave(fixz, if (ours) refm else "HEAD", lose)) or !(try dropIdx(fixz, lose))) return false;
if (!(try takeSide(fixz, ours, if (ours) ourp else thrp))) return false;
try done.put(twin, {});
dels += 1;
continue;
}
}
if (!(try takeSide(fixz, lok, file))) return false;
}
const fin = (try ctxz.tool(&.{ "git", "-c", "commit.gpgsign=false", "commit", "--no-edit", "-q" }, envp)) orelse return false;
if (fin.code != 0) return false;
try facts.append(ctxz.allo, cx.mkfa("conf", stav, try std.fmt.allocPrint(ctxz.allo, "resolved {d} file(s): the newer edit wins, a delete beats an edit ({d}), losers saved in {s}/_{s}-{s}: {s}", .{ files.len, dels, CF.tras, tag, stmp, cx.clip(try std.mem.join(ctxz.allo, ", ", files)) })));
return true;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
