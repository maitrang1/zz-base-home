// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Walk roots, collect plan items from files and links
// Flo: stack of dirs > skip listed dirs > per dir build relative forms (+ bare name forms for text files) > note same-name twins (not the old path's own mirrors) > per file load, scan, classify > links read and scanned > items | judge: bare-name hits after the walk, by twins
// I/O: roots + Conf + Targ > Outc {items, lrefs, counts, twins} (never follows links, never writes)
// ===================================================================
const std = @import("std");
const osys = @import("ut-osys-adap.zig");
const vari = @import("ut-path-vari.zig");
const stex = @import("se-scan-text.zig");
const plan = @import("pl-plan-buil.zig");
const cfgz = @import("cf-conf-load.zig");
const risk = @import("ut-risk-clas.zig");
const ldz = @import("ut-file-load.zig");
const CF = .{ .mbyt = 1024 * 1024, .linz = 4096, .nprf = "\\??\\" };
pub const Wstat = struct { dirs: usize = 0, filz: usize = 0, scan: usize = 0, bina: usize = 0, bigz: usize = 0, errz: usize = 0, link: usize = 0 };
pub const Twin = struct { name: []const []const u8 = &.{}, stem: []const []const u8 = &.{} };
pub const Targ = struct { osy: osys.Osys, old: []const u8, new: []const u8, olds: []const vari.Vari, news: []const vari.Vari, bolds: []const vari.Vari = &.{}, bnews: []const vari.Vari = &.{}, home: []const u8 = "", names: vari.Pair = .{ .olds = &.{}, .news = &.{} }, twin: Twin = .{}, mirr: []const []const u8 = &.{} };
pub const Outc = struct { items: std.ArrayList(plan.Item) = .empty, lrefs: std.ArrayList(plan.Lref) = .empty, wst: Wstat = .{}, tnam: std.ArrayList([]const u8) = .empty, tstm: std.ArrayList([]const u8) = .empty };
const Node = struct { path: []const u8, deep: u32 };
pub const Pair = vari.Pair;
pub const Verd = enum { appl, comp, drop };
fn nameText(targ: Targ, kind: vari.Kind) []const u8 { for (targ.names.olds) |item| { if (item.kind == kind) return item.text; } return ""; }
fn plain(name: []const u8) bool { for (name) |byte| { if (std.ascii.isDigit(byte) or byte == '-' or byte == '_' or byte == '.') return false; } return true; }
fn compCount(path: []const u8) usize { const rest = path[osys.rootOf(path).len..]; return if (rest.len == 0) 0 else std.mem.count(u8, rest, "/") + 1; }
pub fn distOf(osy: osys.Osys, left: []const u8, righ: []const u8) usize {
const lenl = compCount(left);
const lenr = compCount(righ);
if (!osys.eqlz(osy, osys.rootOf(left), osys.rootOf(righ))) return lenl + lenr + 1;
var lpos = std.mem.splitScalar(u8, left[osys.rootOf(left).len..], '/');
var rpos = std.mem.splitScalar(u8, righ[osys.rootOf(righ).len..], '/');
var comn: usize = 0;
while (comn < @min(lenl, lenr)) : (comn += 1) {
const lcmp = lpos.next() orelse break;
const rcmp = rpos.next() orelse break;
if (!osys.eqlz(osy, lcmp, rcmp)) break;
}
return lenl + lenr - 2 * comn;
}
fn tailSame(osy: osys.Osys, left: []const u8, righ: []const u8, deep: u8) bool {
var ldir = osys.dirOf(left);
var rdir = osys.dirOf(righ);
for (0..deep) |_| {
if (!osys.eqlz(osy, osys.baseOf(ldir), osys.baseOf(rdir))) return false;
ldir = osys.dirOf(ldir);
rdir = osys.dirOf(rdir);
}
return true;
}
pub fn judge(targ: Targ, path: []const u8, kind: vari.Kind, deep: u8) Verd {
const osy = targ.osy;
const dold = distOf(osy, osys.dirOf(path), osys.dirOf(targ.old));
var twin = false;
for (if (kind == .stem) targ.twin.stem else targ.twin.name) |cand| {
if (!tailSame(osy, targ.old, cand, deep)) continue;
if (distOf(osy, osys.dirOf(path), osys.dirOf(cand)) < dold) return .drop;
twin = true;
}
if (twin or (deep == 0 and plain(nameText(targ, kind)))) return .comp;
return .appl;
}
pub fn judgeAll(conf: cfgz.Conf, targ: Targ, items: *std.ArrayList(plan.Item)) void {
var keep: usize = 0;
for (items.items) |item| {
var curr = item;
if (curr.kind == .name or curr.kind == .stem) switch (judge(targ, curr.path, curr.kind, curr.deep)) {
.drop => continue,
.comp => { const decd = plan.decide(conf, curr.mask, .bare, false, true); curr.kind = .bare; curr.clas = decd.clas; curr.mask = decd.mask; curr.skip = decd.skip; },
.appl => {},
};
items.items[keep] = curr;
keep += 1;
}
items.shrinkRetainingCapacity(keep);
}
pub fn textPair(sara: std.mem.Allocator, targ: Targ, pair: Pair) !Pair { return .{ .olds = try std.mem.concat(sara, vari.Vari, &.{ pair.olds, targ.names.olds }), .news = try std.mem.concat(sara, vari.Vari, &.{ pair.news, targ.names.news }) }; }
fn twinAdd(perm: std.mem.Allocator, targ: Targ, name: []const u8, full: []const u8, outc: *Outc) !void {
if (targ.names.olds.len == 0 or osys.eqlz(targ.osy, full, targ.old)) return;
for (targ.mirr) |mold| { if (osys.eqlz(targ.osy, full, mold)) return; }
if (osys.eqlz(targ.osy, name, targ.names.olds[0].text)) try outc.tnam.append(perm, try perm.dupe(u8, full));
const stem = nameText(targ, .stem);
if (stem.len > 0 and osys.eqlz(targ.osy, vari.stemOf(name), stem)) try outc.tstm.append(perm, try perm.dupe(u8, full));
}
pub fn variDir(sara: std.mem.Allocator, targ: Targ, dirz: []const u8) !Pair {
const inzd = osys.insid(targ.osy, dirz, targ.old) or osys.insid(targ.osy, dirz, targ.new);
const rela = if (inzd) &[_]vari.Vari{} else try vari.relaVari(sara, targ.osy, dirz, targ.old);
const relb = if (inzd) &[_]vari.Vari{} else try vari.relaVari(sara, targ.osy, dirz, targ.new);
if (rela.len != relb.len) return stex.Erro.ShapeMismatch;
return .{ .olds = try std.mem.concat(sara, vari.Vari, &.{ targ.olds, rela }), .news = try std.mem.concat(sara, vari.Vari, &.{ targ.news, relb }) };
}
pub fn skipDir(osy: osys.Osys, name: []const u8, path: []const u8, skps: []const []const u8) bool {
for (skps) |skip| {
if (std.mem.indexOfScalar(u8, skip, '/') == null) { if (osys.eqlz(osy, name, skip)) return true; continue; }
if (osys.eqlz(osy, path, skip)) return true;
if (path.len > skip.len and path[path.len - skip.len - 1] == '/' and osys.hasSuf(osy, path, skip)) return true;
}
return false;
}
fn extSkip(osy: osys.Osys, name: []const u8, list: []const []const u8) bool { for (list) |ext| { if (osys.hasSuf(osy, name, ext)) return true; } return false; }
fn fileScan(perm: std.mem.Allocator, scra: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, targ: Targ, full: []const u8, olds: []const vari.Vari, news: []const vari.Vari, outc: *Outc) !void {
const osy = targ.osy;
outc.wst.filz += 1;
for (conf.skip_path_list) |skip| { if (osys.eqlz(osy, full, skip)) return; }
if (extSkip(osy, osys.baseOf(full), conf.scan_skip_ext)) { outc.wst.bina += 1; return; }
const nati = try osys.natiForm(scra, osy, full);
const raww = std.Io.Dir.cwd().readFileAlloc(iozz, nati, scra, .limited(conf.scan_maxz * CF.mbyt)) catch |err| {
if (std.mem.eql(u8, @errorName(err), "StreamTooLong")) outc.wst.bigz += 1 else outc.wst.errz += 1;
return;
};
const load = ldz.loadz(scra, raww) catch { outc.wst.errz += 1; return; };
const binz = load.enc == .binz;
if (binz) {
outc.wst.bina += 1;
if (raww.len > conf.scan_binz_maxz * CF.mbyt) return;
} else outc.wst.scan += 1;
const pmask = risk.pathMask(osy, conf, targ.home, full);
const hits = try stex.scanText(scra, osy, load.text, if (binz) targ.bolds else olds, if (binz) targ.bnews else news);
if (hits.len == 0) return;
const pdup = try perm.dupe(u8, full);
for (hits) |hit| {
const decd = plan.decide(conf, pmask, hit.kind, binz, hit.newz.len == hit.lenz);
try outc.items.append(perm, .{ .path = pdup, .line = hit.line, .offz = hit.offz, .lenz = hit.lenz, .kind = hit.kind, .clas = decd.clas, .mask = decd.mask, .skip = decd.skip, .newz = try perm.dupe(u8, hit.newz), .deep = hit.deep });
}
}
fn linkScan(perm: std.mem.Allocator, sara: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, targ: Targ, dirz: std.Io.Dir, name: []const u8, full: []const u8, olds: []const vari.Vari, news: []const vari.Vari, outc: *Outc) !void {
var buff: [CF.linz]u8 = undefined;
const lenz = dirz.readLink(iozz, name, &buff) catch { outc.wst.errz += 1; return; };
outc.wst.link += 1;
const whol = buff[0..lenz];
const pref: []const u8 = if (std.mem.startsWith(u8, whol, CF.nprf)) whol[0..CF.nprf.len] else "";
const tgt = whol[pref.len..];
const hits = try stex.scanText(sara, targ.osy, tgt, olds, news);
if (hits.len == 0) return;
const pmask = risk.pathMask(targ.osy, conf, targ.home, full);
var mask: u16 = pmask;
var skip = false;
var outz: std.ArrayList(u8) = .empty;
var curz: usize = 0;
try outz.appendSlice(sara, pref);
for (hits) |hit| {
const decd = plan.decide(conf, pmask, if (hit.kind == .bare) .rela else hit.kind, false, true);
mask |= decd.mask;
if (decd.skip) skip = true;
try outz.appendSlice(sara, tgt[curz..hit.offz]);
try outz.appendSlice(sara, hit.newz);
curz = hit.offz + hit.lenz;
}
try outz.appendSlice(sara, tgt[curz..]);
try outc.lrefs.append(perm, .{ .kind = .link, .name = try perm.dupe(u8, full), .oldv = try perm.dupe(u8, whol), .newv = try perm.dupe(u8, outz.items), .clas = plan.firstOf(mask), .mask = mask, .skip = skip });
}
pub fn walkRoot(perm: std.mem.Allocator, back: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, targ: Targ, root: []const u8, skps: []const []const u8, outc: *Outc) !void {
var stak: std.ArrayList(Node) = .empty;
defer { for (stak.items) |node| back.free(node.path); stak.deinit(back); }
try stak.append(back, .{ .path = try back.dupe(u8, root), .deep = 0 });
while (stak.pop()) |node| {
defer back.free(node.path);
var scra = std.heap.ArenaAllocator.init(back);
defer scra.deinit();
const sara = scra.allocator();
outc.wst.dirs += 1;
var dirz = std.Io.Dir.cwd().openDir(iozz, try osys.natiForm(sara, targ.osy, node.path), .{ .iterate = true }) catch { outc.wst.errz += 1; continue; };
defer dirz.close(iozz);
const pair = try variDir(sara, targ, node.path);
const tpar = try textPair(sara, targ, pair);
const slsh: []const u8 = if (node.path[node.path.len - 1] == '/') "" else "/";
var iter = dirz.iterate();
while (iter.next(iozz) catch { outc.wst.errz += 1; break; }) |entr| {
const full = try std.fmt.allocPrint(sara, "{s}{s}{s}", .{ node.path, slsh, entr.name });
try twinAdd(perm, targ, entr.name, full, outc);
switch (entr.kind) {
.directory => { if (node.deep + 1 > conf.scan_deep or skipDir(targ.osy, entr.name, full, skps)) continue; try stak.append(back, .{ .path = try back.dupe(u8, full), .deep = node.deep + 1 }); },
.file => { var fara = std.heap.ArenaAllocator.init(back); defer fara.deinit(); try fileScan(perm, fara.allocator(), iozz, conf, targ, full, tpar.olds, tpar.news, outc); },
.sym_link => try linkScan(perm, sara, iozz, conf, targ, dirz, entr.name, full, pair.olds, pair.news, outc),
else => {},
}
}
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
