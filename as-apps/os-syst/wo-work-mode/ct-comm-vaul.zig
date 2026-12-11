// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: wo-work-mode secr sync|pull|push|stat: secr <> encr vault
// Flo: checks > fetch (live) > far = new remote tips or HEAD bundle > scan secr > plan > big rail + delete brake > dry-run stop | merge tips > new bundle (age) > scan > commit > push both, verify heads > far first, then near writes (losers to the repo trash <trash>/_secr) > base hashes > stamp
// I/O: Ctxz + mode + [--bigz] [--only PATT] > facts, exit 0 ok / 1 failed / 3 drift / 4 blocked (sy-sync-rule.txt)
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const exit = @import("ct-exit-code.zig");
const plan = @import("ru-vaul-plan.zig");
const disk = @import("ru-vaul-disk.zig");
const gitz = @import("ru-vaul-gitz.zig");
const fars = @import("ru-vaul-farz.zig");
const CF = .{ .pathz = 8 };
const Opts = struct { bigz: bool = false, only: ?[]const u8 = null };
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
fn passThru(opts: Opts, skip: []const []const u8, hold: []const []const u8, path: []const u8) bool {
if (disk.listMatch(path, skip)) return true;
if (opts.only) |patt| { if (!disk.pattMatch(path, patt)) return true; }
for (hold) |item| { if (std.mem.eql(u8, item, path)) return true; }
return false;
}
fn nearApply(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), acts: []const plan.Act, near: *const std.StringHashMap(plan.Item), oldf: *const gitz.Bund, newf: *const gitz.Bund, root: []const u8) !void {
const trsh = try ctxz.trshRoot();
const stmp = try disk.stamShort(ctxz.allo, ctxz.nowz());
var race: std.ArrayList([]const u8) = .empty;
var save: std.ArrayList([]const u8) = .empty;
var kept: std.ArrayList([]const u8) = .empty;
var drop: std.ArrayList([]const u8) = .empty;
for (acts) |act| {
if (act.kind == .keep) { try kept.append(ctxz.allo, act.path); continue; }
if (act.kind == .drop) { try drop.append(ctxz.allo, act.path); continue; }
if (act.kind == .wonnear or act.kind == .dropwon) { if (act.kind == .dropwon) try drop.append(ctxz.allo, act.path); if (oldf.files.get(act.path)) |lose| { _ = try disk.asideWrit(ctxz.allo, ctxz.iozz, trsh, act.path, lose.data, stmp); try save.append(ctxz.allo, act.path); } continue; }
if (!plan.nearWrite(act.kind)) continue;
if (!(try disk.raceFree(ctxz.allo, ctxz.iozz, root, act.path, near.get(act.path)))) { try race.append(ctxz.allo, act.path); continue; }
if (act.kind == .wonfar or act.kind == .aside) { _ = try disk.asideMove(ctxz.allo, ctxz.iozz, root, trsh, act.path, stmp); try save.append(ctxz.allo, act.path); }
if (act.kind == .aside) continue;
const entr = newf.files.get(act.path) orelse continue;
try disk.atomWrit(ctxz.allo, ctxz.iozz, try std.fs.path.join(ctxz.allo, &.{ root, act.path }), entr.data);
}
if (drop.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("dele", .okay, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) gone here, dropped from the vault (other devices move their copy aside): {s}", .{ drop.items.len, try joinFew(ctxz, drop.items) })));
if (save.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("lose", .okay, try std.fmt.allocPrint(ctxz.allo, "{d} loser(s) saved under {s}/{s}: {s}", .{ save.items.len, trsh, disk.CF.tras, try joinFew(ctxz, save.items) })));
if (race.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("race", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) changed during the sync, left alone: {s}", .{ race.items.len, try joinFew(ctxz, race.items) })));
if (kept.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("tomb", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} moved-away path(s) edited here, kept local and never pushed: {s}", .{ kept.items.len, try joinFew(ctxz, kept.items) })));
}
fn brake(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), summ: []const u8, acts: []const plan.Act, nown: usize, totl: usize) !bool {
var dels: usize = 0;
for (acts) |act| { if (plan.isDele(act.kind)) dels += 1; }
if (nown == 0 and totl > 0 and dels > 0) { try facts.append(ctxz.allo, cx.mkfa("brak", .fail, try std.fmt.allocPrint(ctxz.allo, "{s}; secr is empty but the vault has {d} file(s) (missing drive or wrong home?): review, then rerun with --bigz", .{ summ, totl }))); return true; }
if (dels > ctxz.conf.vaul_bigz_file or dels * 100 > ctxz.conf.vaul_dele_pcnt * totl) { try facts.append(ctxz.allo, cx.mkfa("brak", .fail, try std.fmt.allocPrint(ctxz.allo, "{s}; {d} delete(s) of {d} file(s), over {d} files or {d}%: review, then rerun with --bigz", .{ summ, dels, totl, ctxz.conf.vaul_bigz_file, ctxz.conf.vaul_dele_pcnt }))); return true; }
return false;
}
fn baseSave(ctxz: *const cx.Ctxz, opts: Opts, skip: []const []const u8, root: []const u8, newf: *const gitz.Bund, bful: *const std.StringHashMap([]const u8)) !void {
const scan = try disk.scan(ctxz.allo, ctxz.iozz, root, skip, ctxz.conf.vaul_file_maxz);
var base = std.StringHashMap([]const u8).init(ctxz.allo);
var bit = bful.iterator();
while (bit.next()) |ent| { if (!disk.listMatch(ent.key_ptr.*, skip) and passThru(opts, skip, scan.hold, ent.key_ptr.*)) try base.put(ent.key_ptr.*, ent.value_ptr.*); }
for (scan.items) |item| {
if (passThru(opts, skip, scan.hold, item.path)) continue;
const entr = newf.files.get(item.path) orelse continue;
const shaz = try disk.shaHex(ctxz.allo, entr.data);
if (std.mem.eql(u8, shaz, item.shaz)) try base.put(item.path, shaz);
}
try disk.baseWrit(ctxz.allo, ctxz.iozz, try gitz.basePath(ctxz, gitz.CF.mani), &base);
}
fn syncOnce(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), mode: plan.Mode, opts: Opts, last: bool) !bool {
if (ctxz.ladd.live and !(try fars.fetchAll(ctxz, facts))) return true;
const farz = (try fars.farLoad(ctxz, facts)) orelse return true;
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
var cnts = std.EnumArray(plan.Kind, usize).initFill(0);
for (plnz.acts) |act| { cnts.getPtr(act.kind).* += 1; if (plan.nearWrite(act.kind)) nwri += 1; if (plan.farWrite(act.kind)) fwri += 1; }
if (scan.hold.len > 0) try facts.append(ctxz.allo, cx.mkfa("hold", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) held (too big, unreadable or unsafe name), never synced or overwritten: {s}", .{ scan.hold.len, try joinFew(ctxz, scan.hold) })));
const summ = try std.fmt.allocPrint(ctxz.allo, "{s}: {d} same, {d} to far, {d} to near, {d} clash (near won {d}, far won {d}), {d} move, {d} drop, {d} aside, {d} kept", .{ @tagName(mode), cnts.get(.same), cnts.get(.tofar), cnts.get(.tonear), cnts.get(.wonnear) + cnts.get(.wonfar), cnts.get(.wonnear), cnts.get(.wonfar), cnts.get(.move), cnts.get(.drop) + cnts.get(.dropwon), cnts.get(.aside), cnts.get(.keep) });
if ((nwri > ctxz.conf.vaul_bigz_file or fwri > ctxz.conf.vaul_bigz_file) and !opts.bigz) { try facts.append(ctxz.allo, cx.mkfa("bigz", .bloc, try std.fmt.allocPrint(ctxz.allo, "{s}; over {d} files on one side: review, then rerun with --bigz", .{ summ, ctxz.conf.vaul_bigz_file }))); return true; }
if (!opts.bigz) { if (try brake(ctxz, facts, summ, plnz.acts, nlst.items.len, @max(flst.items.len, base.count()))) return true; }
if (!ctxz.ladd.live) { try facts.append(ctxz.allo, cx.mkfa("plan", .okay, try std.fmt.allocPrint(ctxz.allo, "dry-run (last fetch): would {s}", .{summ}))); return true; }
const newf = if (mode == .pull) farz.bund else try fars.farBuild(ctxz, plnz.acts, plnz.tombs, &farz.bund, &near, &scan.data);
if (mode != .pull) {
if (!(try fars.farCommit(ctxz, facts, farz, &newf, fwri > 0 or plnz.tombs.len > 0))) { try fars.treeReset(ctxz, facts); return true; }
const pshd = (try fars.farPush(ctxz, facts, last)) orelse return true;
if (!pshd) return false;
} else if (try fars.ffwdOkay(ctxz, farz)) { if (!(try gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", farz.newt[0] }))) return true; }
try nearApply(ctxz, facts, plnz.acts, &near, &farz.bund, &newf, root);
try baseSave(ctxz, opts, skip, root, &newf, &bful);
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
while (tryn < tryz) : (tryn += 1) { facts.clearRetainingCapacity(); if (try syncOnce(ctxz, &facts, mode, opts, tryn + 1 == tryz)) break; }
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
