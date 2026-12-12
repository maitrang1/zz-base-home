// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Scan stage shared by plan, run and verify
// Flo: check old/new pair (+ free mirror names) > roots (repo by default, every drive with --alls, or scan_root_list) + skip list > mirrors: <tena or mirr_root_list>/<repo path> and its partner folders that exist, plus their <name>.db and <name>-<nich>.db files (renamed before the folder) > build forms (text + binary + bare name, repo folder count, exe names, exe folders and link folders) > walk roots > judge bare names by twins > locations (--alls or own roots) > items + lrefs + mirrors
// I/O: normalized old/new + Ctxz > checked pair, Scan {items, lrefs, counts, twins, mirr}
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const osys = @import("ut-osys-adap.zig");
const vari = @import("ut-path-vari.zig");
const walk = @import("se-scan-walk.zig");
const plan = @import("pl-plan-buil.zig");
const loca = @import("sy-loca-list.zig");
const part = @import("ru-flow-part.zig");
pub const Bad = enum { none, oldz_miss, newz_exis, sibl_only, same_name, mirr_exis };
pub const Mirr = struct { old: []const u8, new: []const u8, own: bool = false, sufx: []const u8 = "" };
pub const Scan = struct { items: []plan.Item, lrefs: []plan.Lref, wst: walk.Wstat, twin: walk.Twin = .{}, mirr: []const Mirr = &.{} };
pub fn checkPair(ctxz: *const cx.Ctxz, old: []const u8, new: []const u8) Bad {
const osy = ctxz.osy;
if (!ctxz.exists(old)) return .oldz_miss;
if (!osys.eqlz(osy, osys.dirOf(old), osys.dirOf(new))) return .sibl_only;
const bold = osys.baseOf(old);
const bnew = osys.baseOf(new);
if (std.mem.eql(u8, bold, bnew)) return .same_name;
if (osys.eqlz(osy, bold, bnew)) return .none;
if (ctxz.exists(new)) return .newz_exis;
for (mirrOf(ctxz, old, new) catch &.{}) |mir| { if (ctxz.exists(mir.new)) return .mirr_exis; }
return .none;
}
pub fn badText(bad: Bad) []const u8 {
return switch (bad) {
.none => "",
.oldz_miss => "rr-name-upda: old path not found. Check the spelling and run again.\n",
.newz_exis => "rr-name-upda: new path already exists. Pick a free name.\n",
.sibl_only => "rr-name-upda: rename keeps the same parent folder. A move is not built yet.\n",
.same_name => "rr-name-upda: old and new names are the same. Nothing to do.\n",
.mirr_exis => "rr-name-upda: a data folder or database with the new name already exists. Move it away first.\n",
};
}
pub fn rootsOf(ctxz: *const cx.Ctxz, old: []const u8) ![]const []const u8 {
if (ctxz.ladd.alls) {
if (ctxz.osy.wind and ctxz.conf.scan_alls_driv) {
const drvs = try osys.drivesFixed(ctxz.allo);
if (drvs.len > 0) return @ptrCast(drvs);
}
return try ctxz.allo.dupe([]const u8, &.{osys.rootOf(old)});
}
if (ctxz.conf.scan_root_list.len == 0) return try ctxz.allo.dupe([]const u8, &.{try ctxz.repoRoot()});
var list: std.ArrayList([]const u8) = .empty;
for (ctxz.conf.scan_root_list) |raww| try list.append(ctxz.allo, try ctxz.absOf(raww));
return list.toOwnedSlice(ctxz.allo);
}
pub fn normList(allo: std.mem.Allocator, osy: osys.Osys, list: []const []const u8) ![]const []const u8 {
const outz = try allo.alloc([]const u8, list.len);
for (list, 0..) |item, indx| {
const dupe = try allo.dupe(u8, item);
if (osy.wind) std.mem.replaceScalar(u8, dupe, '\\', '/');
outz[indx] = dupe;
}
return outz;
}
pub fn skipsOf(ctxz: *const cx.Ctxz) ![]const []const u8 {
var list: std.ArrayList([]const u8) = .empty;
for (try normList(ctxz.allo, ctxz.osy, ctxz.conf.scan_skip_list)) |item| try list.append(ctxz.allo, item);
try list.append(ctxz.allo, try ctxz.dirzData());
return list.toOwnedSlice(ctxz.allo);
}
pub fn repoRel(ctxz: *const cx.Ctxz, old: []const u8) ?[]const u8 {
const repo = ctxz.repoRoot() catch return null;
if (old.len <= repo.len or !osys.insid(ctxz.osy, old, repo)) return null;
return std.mem.trimStart(u8, old[repo.len..], "/");
}
pub fn mirrOf(ctxz: *const cx.Ctxz, old: []const u8, new: []const u8) ![]const Mirr {
const rela = repoRel(ctxz, old) orelse return &.{};
const relb = try std.fmt.allocPrint(ctxz.allo, "{s}{s}", .{ rela[0 .. rela.len - osys.baseOf(rela).len], osys.baseOf(new) });
const data = try ctxz.dirzData();
var roots: std.ArrayList([]const u8) = .empty;
try roots.append(ctxz.allo, try ctxz.tenaRoot());
for (ctxz.conf.mirr_root_list) |raww| try roots.append(ctxz.allo, try ctxz.homeAbs(raww));
var list: std.ArrayList(Mirr) = .empty;
for (roots.items) |root| {
const base = std.mem.trimEnd(u8, root, "/");
const mold = try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ base, rela });
if (!osys.eqlz(ctxz.osy, mold, old) and ctxz.exists(mold)) try mirrAdd(ctxz, &list, mold, try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ base, relb }), data);
for (try part.partDirs(ctxz, base, rela)) |pdir| try mirrAdd(ctxz, &list, try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ pdir.top, pdir.glob }), try std.fmt.allocPrint(ctxz.allo, "{s}/{s}{s}", .{ pdir.top, pdir.glob[0 .. pdir.glob.len - osys.baseOf(pdir.glob).len], osys.baseOf(new) }), data);
}
return list.toOwnedSlice(ctxz.allo);
}
fn mirrAdd(ctxz: *const cx.Ctxz, list: *std.ArrayList(Mirr), mold: []const u8, mnew: []const u8, data: []const u8) !void {
const bold = osys.baseOf(mold);
if (ctxz.isDir(mold) and !std.mem.eql(u8, bold, osys.baseOf(mnew))) for (try part.dbList(ctxz, mold, bold)) |file| {
const fnam = osys.baseOf(file);
const sufx = try ctxz.allo.dupe(u8, fnam[bold.len..]);
try list.append(ctxz.allo, .{ .old = try std.fmt.allocPrint(ctxz.allo, "{s}/{s}", .{ mold, file }), .new = try std.fmt.allocPrint(ctxz.allo, "{s}/{s}{s}{s}", .{ mold, file[0 .. file.len - fnam.len], osys.baseOf(mnew), sufx }), .own = osys.insid(ctxz.osy, data, mold), .sufx = sufx });
};
try list.append(ctxz.allo, .{ .old = mold, .new = mnew, .own = osys.insid(ctxz.osy, data, mold) });
}
fn sufxOf(ctxz: *const cx.Ctxz, mirs: []const Mirr) ![]const []const u8 {
var outz: std.ArrayList([]const u8) = .empty;
for (mirs) |mir| {
if (!std.mem.endsWith(u8, mir.sufx, part.CF.exte)) continue;
for (outz.items) |seen| { if (std.mem.eql(u8, seen, mir.sufx)) break; } else try outz.append(ctxz.allo, mir.sufx);
}
const nich = for (outz.items) |seen| { if (seen[0] == '-') break true; } else false;
if (nich) for (part.CF.hold) |hold| try outz.append(ctxz.allo, try std.fmt.allocPrint(ctxz.allo, "-{s}{s}", .{ hold, part.CF.exte }));
try outz.append(ctxz.allo, part.CF.tmpl ++ part.CF.exte); // a format string builds the db name even with no db file on this device
return outz.toOwnedSlice(ctxz.allo);
}
fn rlenOf(ctxz: *const cx.Ctxz, old: []const u8) u8 { const rela = repoRel(ctxz, old) orelse return 0; return @intCast(@min(std.mem.count(u8, rela, "/"), 255)); }
fn linkOf(ctxz: *const cx.Ctxz, old: []const u8) ![]const []const u8 {
const rela = repoRel(ctxz, old) orelse return &.{};
const pdir = std.mem.trimEnd(u8, rela[0 .. rela.len - osys.baseOf(rela).len], "/");
var outz: std.ArrayList([]const u8) = .empty;
for (ctxz.conf.link_dirz_list) |item| {
const eqlx = std.mem.indexOfScalar(u8, item, '=') orelse continue;
const targ = std.mem.trim(u8, item[eqlx + 1 ..], "/");
if (eqlx > 0 and osys.eqlz(ctxz.osy, targ, pdir)) try outz.append(ctxz.allo, item[0..eqlx]);
}
return outz.toOwnedSlice(ctxz.allo);
}
pub fn targOf(ctxz: *const cx.Ctxz, old: []const u8, new: []const u8) !walk.Targ {
const olds = try vari.absVari(ctxz.allo, ctxz.osy, old);
const news = try vari.absVari(ctxz.allo, ctxz.osy, new);
const home = osys.normPath(ctxz.allo, ctxz.osy, ctxz.home) catch "";
const more: vari.More = .{ .rlen = rlenOf(ctxz, old), .exes = ctxz.conf.exez_exte_list, .exed = ctxz.conf.exez_dirz_list, .link = try linkOf(ctxz, old), .anch = try part.anchList(ctxz), .datz = try sufxOf(ctxz, try mirrOf(ctxz, old, new)) };
return .{ .osy = ctxz.osy, .old = old, .new = new, .olds = olds, .news = news, .bolds = try std.mem.concat(ctxz.allo, vari.Vari, &.{ olds, try vari.u16Vari(ctxz.allo, olds) }), .bnews = try std.mem.concat(ctxz.allo, vari.Vari, &.{ news, try vari.u16Vari(ctxz.allo, news) }), .home = home, .names = try vari.nameVari(ctxz.allo, old, new, ctxz.isDir(old) or ctxz.isDir(new), more) };
}
pub fn locaOn(ctxz: *const cx.Ctxz) bool { return ctxz.conf.loca_on and (ctxz.ladd.alls or ctxz.conf.scan_root_list.len > 0); }
pub fn collect(ctxz: *const cx.Ctxz, old: []const u8, new: []const u8) !Scan {
var targ = try targOf(ctxz, old, new);
const mirs = try mirrOf(ctxz, old, new);
var molds: std.ArrayList([]const u8) = .empty;
for (mirs) |mir| try molds.append(ctxz.allo, mir.old);
targ.mirr = molds.items;
var outc: walk.Outc = .{};
const skps = try skipsOf(ctxz);
var conf = ctxz.conf;
conf.skip_path_list = try normList(ctxz.allo, ctxz.osy, ctxz.conf.skip_path_list);
for (try rootsOf(ctxz, old)) |root| try walk.walkRoot(ctxz.allo, ctxz.gpaz, ctxz.iozz, conf, targ, root, skps, &outc);
targ.twin = .{ .name = outc.tnam.items, .stem = outc.tstm.items };
walk.judgeAll(conf, targ, &outc.items);
if (locaOn(ctxz)) try loca.collect(ctxz, targ, &outc);
return .{ .items = try outc.items.toOwnedSlice(ctxz.allo), .lrefs = try outc.lrefs.toOwnedSlice(ctxz.allo), .wst = outc.wst, .twin = targ.twin, .mirr = mirs };
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
