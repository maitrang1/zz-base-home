// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: wo-work-mode secr sync|pull|push|stat: secr <> encr vault
// Flo: checks > fetch (live) > far = new remote tips or HEAD bundle > scan secr > plan > big rail > dry-run stop | merge tips > new bundle (age) > scan > commit > push both, verify heads > far first, then near writes (losers to zz-dele-auto) > base hashes > stamp
// I/O: Ctxz + mode + [--bigz] [--only PATT] > facts, exit 0 ok / 1 failed / 3 drift / 4 blocked (sy-sync-rule.txt)
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const exit = @import("ct-exit-code.zig");
const tarz = @import("ut-tarz-pack.zig");
const plan = @import("ru-vaul-plan.zig");
const disk = @import("ru-vaul-disk.zig");
const gitz = @import("ru-vaul-gitz.zig");
const CF = .{ .leak = 9, .pathz = 8 };
const Opts = struct { bigz: bool = false, only: ?[]const u8 = null };
const Farz = struct { bund: gitz.Bund, newt: [][]const u8, head: ?[]const u8 };
fn optsParse(args: []const []const u8) !Opts {
var opts: Opts = .{};
var indx: usize = 0;
while (indx < args.len) : (indx += 1) {
if (std.mem.eql(u8, args[indx], "--bigz")) { opts.bigz = true; continue; }
if (std.mem.eql(u8, args[indx], "--only") and indx + 1 < args.len) { indx += 1; opts.only = args[indx]; continue; }
return exit.Erro.Usag;
}
return opts;
}
fn skipList(ctxz: *const cx.Ctxz) ![]const []const u8 {
var list: std.ArrayList([]const u8) = .empty;
try list.appendSlice(ctxz.allo, ctxz.conf.vaul_excl_list);
try list.appendSlice(ctxz.allo, ctxz.conf.vaul_reti_list);
try list.append(ctxz.allo, gitz.CF.tomb);
return list.toOwnedSlice(ctxz.allo);
}
fn joinFew(ctxz: *const cx.Ctxz, list: []const []const u8) ![]const u8 { return cx.clip(try std.mem.join(ctxz.allo, ", ", list[0..@min(list.len, CF.pathz)])); }
fn ready(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !bool {
if (!gitz.exists(ctxz, try gitz.idzzPath(ctxz))) { try facts.append(ctxz.allo, cx.mkfa("idzz", .bloc, "no vault identity on this device: run wo-work-mode secr init --live")); return false; }
if (!gitz.exists(ctxz, try gitz.gitdFile(ctxz, ".git"))) { try facts.append(ctxz.allo, cx.mkfa("gitd", .bloc, "no vault repo: run wo-work-mode secr init --live")); return false; }
if (!gitz.exists(ctxz, try gitz.gitdFile(ctxz, ctxz.conf.vaul_reci_name))) { try facts.append(ctxz.allo, cx.mkfa("reci", .bloc, "no recipients file in the vault repo: run wo-work-mode secr init --live")); return false; }
return true;
}
fn farLoad(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !?Farz {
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
fn passThru(opts: Opts, skip: []const []const u8, hold: []const []const u8, path: []const u8) bool {
if (disk.listMatch(path, skip)) return true;
if (opts.only) |patt| { if (!disk.pattMatch(path, patt)) return true; }
for (hold) |item| { if (std.mem.eql(u8, item, path)) return true; }
return false;
}
fn fetchAll(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !bool {
for (ctxz.conf.vaul_remo_list) |remo| { if (!(try gitz.gitStep(ctxz, facts, try std.fmt.allocPrint(ctxz.allo, "fetz {s}", .{remo}), &.{ "fetch", "-q", remo }))) return false; }
return true;
}
fn mergeTips(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), farz: Farz) !bool {
if (farz.newt.len == 0) return false;
var rest = farz.newt;
if (farz.head == null or try gitz.isAnce(ctxz, farz.head.?, farz.newt[0])) { if (!(try gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", farz.newt[0] }))) return error.MergeFail; rest = farz.newt[1..]; }
if (rest.len == 0) return false;
var args: std.ArrayList([]const u8) = .empty;
try args.appendSlice(ctxz.allo, &.{ "-c", "commit.gpgsign=false", "merge", "-s", "ours", "--no-ff", "--no-commit", "-q" });
try args.appendSlice(ctxz.allo, rest);
if (!(try gitz.gitStep(ctxz, facts, "merg", args.items))) return error.MergeFail;
return true;
}
fn farPush(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), last: bool) !?bool {
const head = (try gitz.revSha(ctxz, "HEAD")) orelse return true;
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = try gitz.revSha(ctxz, try gitz.tipRef(ctxz, remo));
if (tip != null and std.mem.eql(u8, tip.?, head)) continue;
const push = (try gitz.git(ctxz, &.{ "push", "-q", remo, try std.fmt.allocPrint(ctxz.allo, "HEAD:refs/heads/{s}", .{ctxz.conf.vaul_bran_main}) })) orelse { try facts.append(ctxz.allo, cx.mkfa("push", .bloc, "git absent")); return null; };
if (push.code != 0) { if (last) try facts.append(ctxz.allo, cx.mkfa(try std.fmt.allocPrint(ctxz.allo, "push {s}", .{remo}), .fail, try std.fmt.allocPrint(ctxz.allo, "rejected {d} times, device untouched: {s}", .{ ctxz.conf.vaul_tryz_maxz, cx.clip(cx.trim(push.errz)) }))); return false; }
}
for (ctxz.conf.vaul_remo_list) |remo| {
const lsrm = (try gitz.git(ctxz, &.{ "ls-remote", remo, try std.fmt.allocPrint(ctxz.allo, "refs/heads/{s}", .{ctxz.conf.vaul_bran_main}) })) orelse return null;
if (lsrm.code != 0 or !std.mem.startsWith(u8, cx.trim(lsrm.outz), head)) { try facts.append(ctxz.allo, cx.mkfa(try std.fmt.allocPrint(ctxz.allo, "head {s}", .{remo}), .fail, "remote head differs from the local vault head after push: device untouched")); return null; }
}
try facts.append(ctxz.allo, cx.mkfa("push", .okay, ""));
return true;
}
fn nearApply(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), acts: []const plan.Act, near: *const std.StringHashMap(plan.Item), oldf: *const gitz.Bund, newf: *const gitz.Bund, root: []const u8) !void {
const stmp = try disk.stamShort(ctxz.allo, ctxz.nowz());
var race: std.ArrayList([]const u8) = .empty;
var save: std.ArrayList([]const u8) = .empty;
var kept: std.ArrayList([]const u8) = .empty;
for (acts) |act| {
if (act.kind == .keep) { try kept.append(ctxz.allo, act.path); continue; }
if (act.kind == .wonnear) { if (oldf.files.get(act.path)) |lose| { _ = try disk.asideWrit(ctxz.allo, ctxz.iozz, root, act.path, lose.data, stmp); try save.append(ctxz.allo, act.path); } continue; }
if (!plan.nearWrite(act.kind)) continue;
if (!(try disk.raceFree(ctxz.allo, ctxz.iozz, root, act.path, near.get(act.path)))) { try race.append(ctxz.allo, act.path); continue; }
if (act.kind == .wonfar or act.kind == .aside) { _ = try disk.asideMove(ctxz.allo, ctxz.iozz, root, act.path, stmp); try save.append(ctxz.allo, act.path); }
if (act.kind == .aside) continue;
const entr = newf.files.get(act.path) orelse continue;
try disk.atomWrit(ctxz.allo, ctxz.iozz, try std.fs.path.join(ctxz.allo, &.{ root, act.path }), entr.data);
}
if (save.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("lose", .okay, try std.fmt.allocPrint(ctxz.allo, "{d} loser(s) saved under {s}/zz-dele-auto: {s}", .{ save.items.len, ctxz.conf.secr_home_loca, try joinFew(ctxz, save.items) })));
if (race.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("race", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) changed during the sync, left alone: {s}", .{ race.items.len, try joinFew(ctxz, race.items) })));
if (kept.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("tomb", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} moved-away path(s) edited here, kept local and never pushed: {s}", .{ kept.items.len, try joinFew(ctxz, kept.items) })));
}
fn baseSave(ctxz: *const cx.Ctxz, opts: Opts, skip: []const []const u8, root: []const u8, newf: *const gitz.Bund) !void {
const scan = try disk.scan(ctxz.allo, ctxz.iozz, root, skip, ctxz.conf.vaul_file_maxz);
var base = std.StringHashMap([]const u8).init(ctxz.allo);
for (scan.items) |item| {
if (passThru(opts, skip, scan.hold, item.path)) continue;
const entr = newf.files.get(item.path) orelse continue;
const shaz = try disk.shaHex(ctxz.allo, entr.data);
if (std.mem.eql(u8, shaz, item.shaz)) try base.put(item.path, shaz);
}
try disk.baseWrit(ctxz.allo, ctxz.iozz, try gitz.basePath(ctxz, gitz.CF.mani), &base);
}
fn farBuild(ctxz: *const cx.Ctxz, acts: []const plan.Act, tombs: []const plan.Tomb, oldf: *const gitz.Bund, near: *const std.StringHashMap(plan.Item), data: *const std.StringHashMap([]const u8)) !gitz.Bund {
var files = try oldf.files.clone();
for (acts) |act| {
if (!plan.farWrite(act.kind)) continue;
if (act.kind == .move) _ = files.remove(act.oldp);
const item = near.get(act.path) orelse continue;
try files.put(act.path, .{ .path = act.path, .mtim = item.mtim, .data = data.get(act.path).? });
}
return .{ .files = files, .tombs = try std.mem.concat(ctxz.allo, plan.Tomb, &.{ oldf.tombs, tombs }) };
}
fn syncOnce(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), mode: plan.Mode, opts: Opts, last: bool) !bool {
if (ctxz.ladd.live and !(try fetchAll(ctxz, facts))) return true;
const farz = (try farLoad(ctxz, facts)) orelse return true;
const root = try gitz.secrRoot(ctxz);
const skip = try skipList(ctxz);
const scan = try disk.scan(ctxz.allo, ctxz.iozz, root, skip, ctxz.conf.vaul_file_maxz);
var near = std.StringHashMap(plan.Item).init(ctxz.allo);
var nlst: std.ArrayList(plan.Item) = .empty;
for (scan.items) |item| { try near.put(item.path, item); if (!passThru(opts, skip, scan.hold, item.path)) try nlst.append(ctxz.allo, item); }
var flst: std.ArrayList(plan.Item) = .empty;
var fit = farz.bund.files.valueIterator();
while (fit.next()) |entr| { if (!passThru(opts, skip, scan.hold, entr.path)) try flst.append(ctxz.allo, .{ .path = entr.path, .shaz = try disk.shaHex(ctxz.allo, entr.data), .mtim = entr.mtim, .size = entr.data.len }); }
const bful = try disk.baseRead(ctxz.allo, ctxz.iozz, try gitz.basePath(ctxz, gitz.CF.mani));
var base = std.StringHashMap([]const u8).init(ctxz.allo);
var bit = bful.iterator();
while (bit.next()) |ent| { if (!passThru(opts, skip, scan.hold, ent.key_ptr.*)) try base.put(ent.key_ptr.*, ent.value_ptr.*); }
const plnz = try plan.plan(ctxz.allo, .{ .near = nlst.items, .far = flst.items, .base = &base, .tombs = farz.bund.tombs, .mode = mode, .tiez = ctxz.conf.vaul_tiez_secz, .minz = ctxz.conf.vaul_move_minz });
var nwri: usize = 0;
var fwri: usize = 0;
var cnts: [9]usize = @splat(0);
for (plnz.acts) |act| { cnts[@intFromEnum(act.kind)] += 1; if (plan.nearWrite(act.kind)) nwri += 1; if (plan.farWrite(act.kind)) fwri += 1; }
if (scan.hold.len > 0) try facts.append(ctxz.allo, cx.mkfa("hold", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) held (too big, unreadable or unsafe name), never synced or overwritten: {s}", .{ scan.hold.len, try joinFew(ctxz, scan.hold) })));
const summ = try std.fmt.allocPrint(ctxz.allo, "{s}: {d} same, {d} to far, {d} to near, {d} clash (near won {d}, far won {d}), {d} move, {d} tomb", .{ @tagName(mode), cnts[0], cnts[1], cnts[2], cnts[3] + cnts[4], cnts[3], cnts[4], cnts[5], cnts[6] + cnts[7] });
if ((nwri > ctxz.conf.vaul_bigz_file or fwri > ctxz.conf.vaul_bigz_file) and !opts.bigz) { try facts.append(ctxz.allo, cx.mkfa("bigz", .bloc, try std.fmt.allocPrint(ctxz.allo, "{s}; over {d} files on one side: review, then rerun with --bigz", .{ summ, ctxz.conf.vaul_bigz_file }))); return true; }
if (!ctxz.ladd.live) { try facts.append(ctxz.allo, cx.mkfa("plan", .okay, try std.fmt.allocPrint(ctxz.allo, "dry-run (last fetch): would {s}", .{summ}))); return true; }
const newf = if (mode == .pull) farz.bund else try farBuild(ctxz, plnz.acts, plnz.tombs, &farz.bund, &near, &scan.data);
if (mode != .pull) {
const ours = mergeTips(ctxz, facts, farz) catch |err| switch (err) { error.MergeFail => return true, else => return err };
const fchg = fwri > 0 or plnz.tombs.len > 0;
if (fchg) { if (!(try gitz.encWrit(ctxz, facts, try gitz.bundMake(ctxz.allo, &newf)))) return true; if (!(try gitz.gitStep(ctxz, facts, "stag", &.{ "add", "--", ctxz.conf.vaul_bund_name }))) return true; }
if (fchg or ours) {
const scnz = (try ctxz.tool(&.{ "gitleaks", "dir", "--redact", "--no-banner", "--exit-code", "9", try gitz.gitdPath(ctxz) }, &.{})) orelse { try facts.append(ctxz.allo, cx.mkfa("scan", .bloc, "gitleaks absent: vault sync stopped, nothing committed")); return true; };
if (scnz.code != 0) { try facts.append(ctxz.allo, cx.mkfa("scan", .fail, if (scnz.code == CF.leak) "LEAK in the vault repo: stopped, nothing committed" else "gitleaks failed: stopped, nothing committed")); return true; }
if (!(try gitz.gitStep(ctxz, facts, "comm", &.{ "-c", "commit.gpgsign=false", "commit", "-q", "-m", try std.fmt.allocPrint(ctxz.allo, "secr {s}", .{ctxz.devi}) }))) return true;
}
const pshd = (try farPush(ctxz, facts, last)) orelse return true;
if (!pshd) return false;
} else if (farz.newt.len > 0 and (farz.head == null or try gitz.isAnce(ctxz, farz.head.?, farz.newt[0]))) _ = try gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", farz.newt[0] });
try nearApply(ctxz, facts, plnz.acts, &near, &farz.bund, &newf, root);
try baseSave(ctxz, opts, skip, root, &newf);
try facts.append(ctxz.allo, cx.mkfa("sync", .okay, summ));
if (try gitz.sizeOver(ctxz)) |byts| try facts.append(ctxz.allo, cx.mkfa("size", .drif, try std.fmt.allocPrint(ctxz.allo, "vault repo is {d} MB (over vaul_repo_maxz): commit less often", .{byts / (1024 * 1024)})));
try ctxz.stamPut("secr", .{ .when = ctxz.nowz(), .okay = true, .note = @tagName(mode) });
return true;
}
pub fn comm(ctxz: *const cx.Ctxz, mode: plan.Mode, args: []const []const u8) !exit.Code {
const opts = try optsParse(args);
var facts: std.ArrayList(fcts.Fact) = .empty;
if (try ready(ctxz, &facts)) {
var tryn: u32 = 0;
const tryz = @max(ctxz.conf.vaul_tryz_maxz, 1);
while (tryn < tryz) : (tryn += 1) { if (try syncOnce(ctxz, &facts, mode, opts, tryn + 1 == tryz)) break; }
}
return ctxz.emit(facts.items);
}
pub fn statRun(ctxz: *const cx.Ctxz) !exit.Code {
var facts: std.ArrayList(fcts.Fact) = .empty;
if (!(try ready(ctxz, &facts))) return ctxz.emit(facts.items);
try facts.append(ctxz.allo, cx.mkfa("idzz", .okay, "vault identity present"));
const head = try gitz.revSha(ctxz, "HEAD");
for (ctxz.conf.vaul_remo_list) |remo| {
const tip = try gitz.revSha(ctxz, try gitz.tipRef(ctxz, remo));
const name = try std.fmt.allocPrint(ctxz.allo, "remo {s}", .{remo});
if (tip == null) { try facts.append(ctxz.allo, cx.mkfa(name, .drif, "no remote tip yet (first sync pushes, or fetch failed)")); continue; }
if (head == null) { try facts.append(ctxz.allo, cx.mkfa(name, .drif, "remote has data, local vault is empty: run secr sync --live")); continue; }
const same = std.mem.eql(u8, tip.?, head.?);
try facts.append(ctxz.allo, cx.mkfa(name, if (same) .okay else .drif, if (same) "in step (last fetch)" else if (try gitz.isAnce(ctxz, tip.?, head.?)) "local ahead: push pending" else "remote ahead or diverged: run secr sync --live"));
}
for ([_][]const u8{ ctxz.conf.vaul_bund_name, ctxz.conf.vaul_idzz_name }) |name| { const path = try gitz.gitdFile(ctxz, name); if (gitz.exists(ctxz, path) and !gitz.headOkay(ctxz, path)) try facts.append(ctxz.allo, cx.mkfa("ageh", .fail, try std.fmt.allocPrint(ctxz.allo, "{s} lacks the age header", .{name}))); }
const root = try gitz.secrRoot(ctxz);
const skip = try skipList(ctxz);
const scan = try disk.scan(ctxz.allo, ctxz.iozz, root, skip, ctxz.conf.vaul_file_maxz);
const base = try disk.baseRead(ctxz.allo, ctxz.iozz, try gitz.basePath(ctxz, gitz.CF.mani));
var chgd: usize = 0;
for (scan.items) |item| { const shaz = base.get(item.path) orelse { chgd += 1; continue; }; if (!std.mem.eql(u8, shaz, item.shaz)) chgd += 1; }
try facts.append(ctxz.allo, cx.mkfa("near", if (chgd > 0) .drif else .okay, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) in secr, {d} changed since the last sync, {d} held", .{ scan.items.len, chgd, scan.hold.len })));
if (try gitz.sizeOver(ctxz)) |byts| try facts.append(ctxz.allo, cx.mkfa("size", .drif, try std.fmt.allocPrint(ctxz.allo, "vault repo is {d} MB (over vaul_repo_maxz)", .{byts / (1024 * 1024)})));
if (ctxz.stamGet("secr")) |stam| try facts.append(ctxz.allo, cx.mkfa("last", .okay, try std.fmt.allocPrint(ctxz.allo, "last sync {d} ({s})", .{ stam.when, stam.note }))) else try facts.append(ctxz.allo, cx.mkfa("last", .drif, "never synced on this device"));
return ctxz.emit(facts.items);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
