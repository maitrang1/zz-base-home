// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: wo-work-mode part init|sync|pull|push|stat: tenant data <> private repo zz-base-part
// Flo: checks > fetch (live) > far bundles > scan data > plan (same rules as the vault) > brakes > dry-run stop | commit + push both > near writes (losers to <trash>/_part, a DB in use waits) > base hashes > stamp
// I/O: Ctxz + mode + [--bigz] > facts, exit 0 ok / 1 failed / 2 usage / 3 drift / 4 blocked. Keys and identity = the vault's
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const exit = @import("ct-exit-code.zig");
const plan = @import("ru-vaul-plan.zig");
const vdsk = @import("ru-vaul-disk.zig");
const gitz = @import("ru-vaul-gitz.zig");
const vfar = @import("ru-vaul-farz.zig");
const disk = @import("ru-part-disk.zig");
const farx = @import("ru-part-farz.zig");
const setp = @import("ct-comm-part-init.zig");
const squa = @import("ct-comm-part-squa.zig");
const CF = .{ .mani = "part-mani.txt", .tmpd = "part-tmp", .pathz = 8, .floor = 5 };
// the vault git helpers read vaul_* keys: hand them the data repo instead
fn view(ctxz: *const cx.Ctxz) cx.Ctxz {
var copy = ctxz.*;
copy.conf.vaul_gitd_name = ctxz.conf.part_gitd_name;
copy.conf.vaul_remo_list = ctxz.conf.part_remo_list;
copy.conf.vaul_bran_main = ctxz.conf.part_bran_main;
copy.conf.vaul_tryz_maxz = ctxz.conf.part_tryz_maxz;
copy.conf.vaul_repo_maxz = ctxz.conf.part_repo_maxz;
return copy;
}
pub fn ruleOf(ctxz: *const cx.Ctxz) disk.Rule { return .{ .incl = ctxz.conf.part_incl_list, .extn = ctxz.conf.part_extn_list, .excl = ctxz.conf.part_excl_list, .maxz = ctxz.conf.part_file_maxz }; }
pub fn keysOf(ctxz: *const cx.Ctxz) !farx.Keys { return .{ .idzz = try gitz.idzzPath(ctxz), .tmpd = try std.fs.path.join(ctxz.allo, &.{ try ctxz.dirzData(), CF.tmpd }) }; }
pub fn maniPath(ctxz: *const cx.Ctxz) ![]u8 { return std.fs.path.join(ctxz.allo, &.{ try ctxz.dirzData(), CF.mani }); }
fn ready(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact)) !bool {
if (!gitz.exists(ctxz, try gitz.idzzPath(ctxz))) { try facts.append(ctxz.allo, cx.mkfa("idzz", .bloc, "no vault identity on this device: run wo-work-mode secr init --live")); return false; }
if (!gitz.exists(ctxz, try gitz.gitdFile(ctxz, ".git")) or !gitz.exists(ctxz, try gitz.gitdFile(ctxz, ctxz.conf.vaul_reci_name))) { try facts.append(ctxz.allo, cx.mkfa("gitd", .bloc, "no data repo on this device: run wo-work-mode part init --live")); return false; }
return true;
}
fn joinFew(ctxz: *const cx.Ctxz, list: []const []const u8) ![]const u8 { return cx.clip(try std.mem.join(ctxz.allo, ", ", list[0..@min(list.len, CF.pathz)])); }
fn passThru(rule: disk.Rule, hold: []const []const u8, path: []const u8) bool {
if (!disk.wanted(rule, path)) return true;
for (hold) |item| { if (std.mem.eql(u8, item, path)) return true; }
return false;
}
fn nearApply(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), acts: []const plan.Act, scnz: *const disk.Scan, oldf: *const gitz.Bund, newf: *const gitz.Bund, wrot: *std.StringHashMap(?[]const u8)) !void {
const root = try ctxz.tenaRoot();
const trsh = try ctxz.trshRoot();
const stmp = try vdsk.stamShort(ctxz.allo, ctxz.nowz());
var race: std.ArrayList([]const u8) = .empty;
var busy: std.ArrayList([]const u8) = .empty;
var save: std.ArrayList([]const u8) = .empty;
var kept: std.ArrayList([]const u8) = .empty;
for (acts) |act| {
if (act.kind == .keep) { try kept.append(ctxz.allo, act.path); continue; }
if (act.kind == .wonnear or act.kind == .dropwon) { if (oldf.files.get(act.path)) |lose| { try disk.asideWrit(ctxz.allo, ctxz.iozz, trsh, act.path, lose.data, stmp); try save.append(ctxz.allo, act.path); } continue; }
if (!plan.nearWrite(act.kind)) continue;
const body: ?[]const u8 = if (act.kind == .aside) null else if (newf.files.get(act.path)) |entr| entr.data else continue;
switch (try disk.applyOne(ctxz.allo, ctxz.iozz, root, trsh, act.path, scnz.mark.get(act.path), body, act.kind == .wonfar, stmp)) {
.race => try race.append(ctxz.allo, act.path),
.busy => try busy.append(ctxz.allo, act.path),
.done => { try wrot.put(act.path, if (body) |data| try disk.shaOf(ctxz.allo, data) else null); if (act.kind != .tonear) try save.append(ctxz.allo, act.path); },
}
}
if (save.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("lose", .okay, try std.fmt.allocPrint(ctxz.allo, "{d} loser(s) saved under {s}/{s}: {s}", .{ save.items.len, trsh, disk.CF.tras, try joinFew(ctxz, save.items) })));
if (race.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("race", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) changed during the sync, left alone: {s}", .{ race.items.len, try joinFew(ctxz, race.items) })));
if (busy.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("busy", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) in use by an app, written on a later run: {s}", .{ busy.items.len, try joinFew(ctxz, busy.items) })));
if (kept.items.len > 0) try facts.append(ctxz.allo, cx.mkfa("tomb", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} moved-away path(s) edited here, kept local and never pushed: {s}", .{ kept.items.len, try joinFew(ctxz, kept.items) })));
}
// a file that could not be written keeps its old base line, so the next run still sees who changed
fn baseSave(ctxz: *const cx.Ctxz, rule: disk.Rule, scnz: *const disk.Scan, newf: *const gitz.Bund, base: *std.StringHashMap([]const u8), wrot: *const std.StringHashMap(?[]const u8)) !void {
var near = std.StringHashMap([]const u8).init(ctxz.allo);
for (scnz.items) |item| try near.put(item.path, item.shaz);
var wit = wrot.iterator();
while (wit.next()) |ent| { if (ent.value_ptr.*) |shaz| try near.put(ent.key_ptr.*, shaz) else _ = near.remove(ent.key_ptr.*); }
var drop: std.ArrayList([]const u8) = .empty;
var bit = base.keyIterator();
while (bit.next()) |key| { if (!passThru(rule, scnz.hold, key.*) and !near.contains(key.*) and !newf.files.contains(key.*)) try drop.append(ctxz.allo, key.*); }
for (drop.items) |key| _ = base.remove(key);
var nit = near.iterator();
while (nit.next()) |ent| { const entr = newf.files.get(ent.key_ptr.*) orelse continue; if (std.mem.eql(u8, try disk.shaOf(ctxz.allo, entr.data), ent.value_ptr.*)) try base.put(ent.key_ptr.*, ent.value_ptr.*); }
try vdsk.baseWrit(ctxz.allo, ctxz.iozz, try maniPath(ctxz), base);
}
fn syncOnce(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), mode: plan.Mode, bigz: bool, last: bool) !bool {
if (ctxz.ladd.live and !(try vfar.fetchAll(ctxz, facts))) return true;
if (try squa.brake(ctxz, facts)) return true;
const keys = try keysOf(ctxz);
const farz = (try farx.farLoad(ctxz, facts, keys)) orelse return true;
const rule = ruleOf(ctxz);
const root = try ctxz.tenaRoot();
const scnz = try disk.scan(ctxz.allo, ctxz.iozz, root, rule, keys.tmpd);
var near = std.StringHashMap(plan.Item).init(ctxz.allo);
var nlst: std.ArrayList(plan.Item) = .empty;
for (scnz.items) |item| { try near.put(item.path, item); if (!passThru(rule, scnz.hold, item.path)) try nlst.append(ctxz.allo, item); }
var flst: std.ArrayList(plan.Item) = .empty;
var fit = farz.bund.files.valueIterator();
while (fit.next()) |entr| { if (!passThru(rule, scnz.hold, entr.path)) try flst.append(ctxz.allo, .{ .path = entr.path, .shaz = try disk.shaOf(ctxz.allo, entr.data), .mtim = entr.mtim, .size = entr.data.len }); }
var full = try vdsk.baseRead(ctxz.allo, ctxz.iozz, try maniPath(ctxz));
var base = std.StringHashMap([]const u8).init(ctxz.allo);
var bit = full.iterator();
while (bit.next()) |ent| { if (!passThru(rule, scnz.hold, ent.key_ptr.*)) try base.put(ent.key_ptr.*, ent.value_ptr.*); }
if (mode == .sync and full.count() == 0) { for (flst.items) |item| { const have = near.get(item.path) orelse continue; if (!std.mem.eql(u8, have.shaz, item.shaz)) { try facts.append(ctxz.allo, cx.mkfa("frst", .bloc, "first run on this device and local files differ from the cloud: run wo-work-mode part pull --live first")); return true; } } }
const plnz = try plan.plan(ctxz.allo, .{ .near = nlst.items, .far = flst.items, .base = &base, .tombs = farz.bund.tombs, .mode = mode, .tiez = ctxz.conf.part_tiez_secz, .minz = ctxz.conf.vaul_move_minz });
var nwri: usize = 0;
var fwri: usize = 0;
var dels: usize = 0;
var cnts = std.EnumArray(plan.Kind, usize).initFill(0);
for (plnz.acts) |act| { cnts.getPtr(act.kind).* += 1; if (plan.nearWrite(act.kind)) nwri += 1; if (plan.farWrite(act.kind)) fwri += 1; if (plan.isDele(act.kind)) dels += 1; }
if (scnz.hold.len > 0) try facts.append(ctxz.allo, cx.mkfa("hold", .drif, try std.fmt.allocPrint(ctxz.allo, "{d} file(s) held (too big, unreadable or a DB that would not copy), never synced or overwritten: {s}", .{ scnz.hold.len, try joinFew(ctxz, scnz.hold) })));
const summ = try std.fmt.allocPrint(ctxz.allo, "{s}: {d} same, {d} to far, {d} to near, {d} clash (near won {d}, far won {d}), {d} move, {d} drop, {d} aside, {d} kept", .{ @tagName(mode), cnts.get(.same), cnts.get(.tofar), cnts.get(.tonear), cnts.get(.wonnear) + cnts.get(.wonfar), cnts.get(.wonnear), cnts.get(.wonfar), cnts.get(.move), cnts.get(.drop) + cnts.get(.dropwon), cnts.get(.aside), cnts.get(.keep) });
if (!bigz) {
if (nwri > ctxz.conf.part_bigz_file or fwri > ctxz.conf.part_bigz_file) { try facts.append(ctxz.allo, cx.mkfa("bigz", .bloc, try std.fmt.allocPrint(ctxz.allo, "{s}; over {d} files on one side: review, then rerun with --bigz", .{ summ, ctxz.conf.part_bigz_file }))); return true; }
const totl = @max(flst.items.len, base.count());
if (dels > ctxz.conf.part_dele_file or (dels > CF.floor and dels * 100 > ctxz.conf.part_dele_pcnt * totl) or (nlst.items.len == 0 and totl > 0 and dels > 0)) { try facts.append(ctxz.allo, cx.mkfa("brak", .fail, try std.fmt.allocPrint(ctxz.allo, "{s}; {d} delete(s) of {d} file(s) (missing drive?): review, then rerun with --bigz", .{ summ, dels, totl }))); return true; }
}
if (!ctxz.ladd.live) { try facts.append(ctxz.allo, cx.mkfa("plan", .okay, try std.fmt.allocPrint(ctxz.allo, "dry-run (last fetch): would {s}", .{summ}))); return true; }
const newf = if (mode == .pull) farz.bund else try vfar.farBuild(ctxz, plnz.acts, plnz.tombs, &farz.bund, &near, &scnz.data);
if (mode != .pull) {
if (!(try farx.farCommit(ctxz, facts, keys, farz, &newf))) { try vfar.treeReset(ctxz, facts); return true; }
const pshd = (try vfar.farPush(ctxz, facts, last)) orelse return true;
if (!pshd) return false;
} else if (farz.newt.len > 0 and !farz.full) { if (!(try gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", farz.newt[0] }))) return true; }
var wrot = std.StringHashMap(?[]const u8).init(ctxz.allo);
try nearApply(ctxz, facts, plnz.acts, &scnz, &farz.bund, &newf, &wrot);
try baseSave(ctxz, rule, &scnz, &newf, &full, &wrot);
try facts.append(ctxz.allo, cx.mkfa("sync", .okay, summ));
if (try gitz.sizeOver(ctxz)) |byts| try facts.append(ctxz.allo, cx.mkfa("size", .drif, try std.fmt.allocPrint(ctxz.allo, "data repo is {d} MB (over part_repo_maxz): run wo-work-mode part squa --live to squash its history", .{byts / (1024 * 1024)})));
try ctxz.stamPut("part", .{ .when = ctxz.nowz(), .okay = true, .note = @tagName(mode) });
return true;
}
pub fn comm(main: *const cx.Ctxz, args: []const []const u8) !exit.Code {
if (args.len == 0) return exit.Erro.Usag;
const subc = args[0];
var bigz = false;
for (args[1..]) |arg| { if (std.mem.eql(u8, arg, "--bigz")) bigz = true else return exit.Erro.Usag; }
const ctxz = view(main);
var facts: std.ArrayList(fcts.Fact) = .empty;
if (std.mem.eql(u8, subc, "init")) try setp.initRun(&ctxz, main, &facts) else if (std.mem.eql(u8, subc, "stat")) { if (try ready(&ctxz, &facts)) try setp.statRun(&ctxz, &facts); } else if (std.mem.eql(u8, subc, "squa")) { if (try ready(&ctxz, &facts)) try squa.squaRun(&ctxz, &facts); } else {
const mode = std.meta.stringToEnum(plan.Mode, subc) orelse return exit.Erro.Usag;
if (try ready(&ctxz, &facts)) {
var tryn: u32 = 0;
const tryz = @max(ctxz.conf.vaul_tryz_maxz, 1);
while (tryn < tryz) : (tryn += 1) { facts.clearRetainingCapacity(); if (try syncOnce(&ctxz, &facts, mode, bigz, tryn + 1 == tryz)) break; }
}
}
return ctxz.emit(facts.items);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
