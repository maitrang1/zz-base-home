// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Data sync far side: one gzip + age bundle per app and per partner
// Flo: list bundles at a rev > decrypt > gunzip > untar, fold diverged tips newest-wins > ff or ours-merge > rewrite only changed bundles > leak scan > commit
// I/O: Ctxz view + temp folder + identity > Farz; plain text only in the temp folder (emptied after), the repo gets age files only
// ===================================================================
const std = @import("std");
const flate = std.compress.flate;
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const gitz = @import("ru-vaul-gitz.zig");
const plan = @import("ru-vaul-plan.zig");
const disk = @import("ru-vaul-disk.zig");
const tarz = @import("ut-tarz-pack.zig");
pub const CF = .{ .suff = ".tar.gz.age", .ptar = "part-near.tmp", .fage = "part-far.age", .dtar = "part-far.tmp", .part = ".part", .maxz = 512 * 1024 * 1024, .deep = 3, .pdir = "pn-part-data/", .pdep = 5, .leak = "9" };
pub const Keys = struct { idzz: []const u8, tmpd: []const u8 };
pub const Farz = struct { bund: gitz.Bund, newt: [][]const u8, head: ?[]const u8, full: bool };
pub fn unitOf(path: []const u8) []const u8 {
const want: usize = if (std.mem.startsWith(u8, path, CF.pdir)) CF.pdep else CF.deep;
var seen: usize = 0;
for (path, 0..) |chr, indx| { if (chr != '/') continue; seen += 1; if (seen == want) return path[0..indx]; }
return path[0 .. std.mem.lastIndexOfScalar(u8, path, '/') orelse path.len];
}
pub fn gzip(allo: std.mem.Allocator, data: []const u8) ![]u8 {
var outw: std.Io.Writer.Allocating = try .initCapacity(allo, 4096);
const buff = try allo.alloc(u8, flate.max_window_len);
const comp = try allo.create(flate.Compress);
comp.* = try flate.Compress.init(&outw.writer, buff, .gzip, .default);
try comp.writer.writeAll(data);
try comp.finish();
return outw.toOwnedSlice();
}
pub fn gunzip(allo: std.mem.Allocator, data: []const u8) ![]u8 {
var inpt: std.Io.Reader = .fixed(data);
var dcmp: flate.Decompress = .init(&inpt, .gzip, try allo.alloc(u8, flate.max_window_len));
return dcmp.reader.allocRemaining(allo, .limited(CF.maxz));
}
fn tmpPath(ctxz: *const cx.Ctxz, keys: Keys, name: []const u8) ![]u8 { return std.fs.path.join(ctxz.allo, &.{ keys.tmpd, name }); }
pub fn namesAt(ctxz: *const cx.Ctxz, rev: []const u8) ![]const []const u8 {
const outp = (try gitz.git(ctxz, &.{ "ls-tree", "-r", "--name-only", rev })) orelse return error.GitAbsent;
if (outp.code != 0) return error.GitFail;
var list: std.ArrayList([]const u8) = .empty;
var iter = std.mem.splitScalar(u8, outp.outz, '\n');
while (iter.next()) |line| { const name = cx.trim(line); if (std.mem.endsWith(u8, name, CF.suff)) try list.append(ctxz.allo, name); }
return list.toOwnedSlice(ctxz.allo);
}
fn openOne(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), keys: Keys, rev: []const u8, name: []const u8) !?gitz.Bund {
const blob = (try gitz.git(ctxz, &.{ "cat-file", "blob", try std.fmt.allocPrint(ctxz.allo, "{s}:{s}", .{ rev, name }) })) orelse return null;
if (blob.code != 0 or !std.mem.startsWith(u8, blob.outz, gitz.CF.head)) { try facts.append(ctxz.allo, cx.mkfa("bund", .fail, try std.fmt.allocPrint(ctxz.allo, "{s} is not an age file: stopped, nothing written", .{name}))); return null; }
const fage = try tmpPath(ctxz, keys, CF.fage);
const dtar = try tmpPath(ctxz, keys, CF.dtar);
try disk.atomWrit(ctxz.allo, ctxz.iozz, fage, blob.outz);
try disk.atomWrit(ctxz.allo, ctxz.iozz, dtar, "");
const decr = (try ctxz.tool(&.{ "age", "-d", "-i", keys.idzz, "-o", dtar, fage }, &.{})) orelse { try facts.append(ctxz.allo, cx.mkfa("decr", .bloc, "age absent")); return null; };
if (decr.code != 0) { try facts.append(ctxz.allo, cx.mkfa("decr", .fail, try std.fmt.allocPrint(ctxz.allo, "cannot decrypt {s} (wrong or lost key?): stopped, nothing written: {s}", .{ name, cx.clip(cx.trim(decr.errz)) }))); return null; }
const packd = try std.Io.Dir.cwd().readFileAlloc(ctxz.iozz, dtar, ctxz.allo, .limited(CF.maxz));
try disk.atomWrit(ctxz.allo, ctxz.iozz, dtar, "");
return try gitz.bundRead(ctxz.allo, try gunzip(ctxz.allo, packd));
}
fn foldRev(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), keys: Keys, rev: []const u8, bund: *gitz.Bund) !bool {
for (try namesAt(ctxz, rev)) |name| {
const more = (try openOne(ctxz, facts, keys, rev, name)) orelse return false;
var mit = more.files.valueIterator();
while (mit.next()) |entr| { const have = bund.files.get(entr.path); if (have == null or entr.mtim > have.?.mtim) try bund.files.put(entr.path, entr.*); }
bund.tombs = try std.mem.concat(ctxz.allo, plan.Tomb, &.{ bund.tombs, more.tombs });
}
return true;
}
pub fn farLoad(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), keys: Keys) !?Farz {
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
var bund: gitz.Bund = .{ .files = std.StringHashMap(tarz.Entr).init(ctxz.allo), .tombs = &.{} };
if (newt.items.len == 0) { if (head != null and !(try foldRev(ctxz, facts, keys, "HEAD", &bund))) return null; } else for (newt.items) |tip| { if (!(try foldRev(ctxz, facts, keys, tip, &bund))) return null; }
const full = newt.items.len > 1 or (newt.items.len == 1 and head != null and !(try gitz.isAnce(ctxz, head.?, newt.items[0])));
if (newt.items.len > 1) try facts.append(ctxz.allo, cx.mkfa("tips", .drif, "the data remotes diverged: folded, newest file wins"));
return .{ .bund = bund, .newt = newt.items, .head = head, .full = full };
}
fn mergeTips(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), farz: Farz) !?bool {
if (farz.newt.len == 0) return false;
var rest = farz.newt;
if (farz.head == null or try gitz.isAnce(ctxz, farz.head.?, farz.newt[0])) { if (!(try gitz.gitStep(ctxz, facts, "ffwd", &.{ "merge", "--ff-only", "-q", farz.newt[0] }))) return null; rest = farz.newt[1..]; }
if (rest.len == 0) return false;
var args: std.ArrayList([]const u8) = .empty;
try args.appendSlice(ctxz.allo, &.{ "-c", "commit.gpgsign=false", "merge", "-s", "ours", "--no-ff", "--no-commit", "-q" });
try args.appendSlice(ctxz.allo, rest);
if (!(try gitz.gitStep(ctxz, facts, "merg", args.items))) return null;
return true;
}
pub fn unitText(allo: std.mem.Allocator, bund: *const gitz.Bund, unit: []const u8) !struct { tar: []const u8, sign: []const u8 } {
var part: gitz.Bund = .{ .files = std.StringHashMap(tarz.Entr).init(allo), .tombs = &.{} };
var keys: std.ArrayList([]const u8) = .empty;
var fit = bund.files.valueIterator();
while (fit.next()) |entr| { if (std.mem.eql(u8, unitOf(entr.path), unit)) { try part.files.put(entr.path, entr.*); try keys.append(allo, entr.path); } }
var tombs: std.ArrayList(plan.Tomb) = .empty;
for (bund.tombs) |tomb| { if (std.mem.eql(u8, unitOf(tomb.oldp), unit)) try tombs.append(allo, tomb); }
part.tombs = tombs.items;
std.mem.sort([]const u8, keys.items, {}, lessStr);
var sign: std.ArrayList(u8) = .empty;
for (keys.items) |key| { try sign.appendSlice(allo, key); try sign.appendSlice(allo, try disk.shaHex(allo, part.files.get(key).?.data)); }
for (tombs.items) |tomb| { try sign.appendSlice(allo, "\ngone "); try sign.appendSlice(allo, tomb.oldp); try sign.appendSlice(allo, tomb.shaz); try sign.appendSlice(allo, tomb.newp); }
return .{ .tar = try gitz.bundMake(allo, &part), .sign = sign.items };
}
fn lessStr(_: void, left: []const u8, rigt: []const u8) bool { return std.mem.lessThan(u8, left, rigt); }
fn unitsOf(allo: std.mem.Allocator, bunds: []const *const gitz.Bund, names: []const []const u8) ![]const []const u8 {
var seen = std.StringHashMap(void).init(allo);
for (bunds) |bund| {
var kit = bund.files.keyIterator();
while (kit.next()) |key| try seen.put(unitOf(key.*), {});
for (bund.tombs) |tomb| try seen.put(unitOf(tomb.oldp), {});
}
for (names) |name| try seen.put(name[0 .. name.len - CF.suff.len], {});
var list: std.ArrayList([]const u8) = .empty;
var uit = seen.keyIterator();
while (uit.next()) |key| try list.append(allo, key.*);
std.mem.sort([]const u8, list.items, {}, lessStr);
return list.toOwnedSlice(allo);
}
fn unitWrit(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), keys: Keys, unit: []const u8, tar: []const u8) !bool {
const ptar = try tmpPath(ctxz, keys, CF.ptar);
try disk.atomWrit(ctxz.allo, ctxz.iozz, ptar, try gzip(ctxz.allo, tar));
const name = try std.mem.concat(ctxz.allo, u8, &.{ unit, CF.suff });
const bund = try gitz.gitdFile(ctxz, name);
const part = try std.mem.concat(ctxz.allo, u8, &.{ bund, CF.part });
if (std.fs.path.dirname(bund)) |parn| try std.Io.Dir.cwd().createDirPath(ctxz.iozz, parn);
const encr = try ctxz.tool(&.{ "age", "-e", "-R", try gitz.gitdFile(ctxz, ctxz.conf.vaul_reci_name), "-o", part, ptar }, &.{});
try disk.atomWrit(ctxz.allo, ctxz.iozz, ptar, "");
const outp = encr orelse { try facts.append(ctxz.allo, cx.mkfa("encr", .bloc, "age absent")); return false; };
if (outp.code != 0) { try facts.append(ctxz.allo, cx.mkfa("encr", .fail, try std.fmt.allocPrint(ctxz.allo, "age failed: {s}", .{cx.clip(cx.trim(outp.errz))}))); return false; }
if (!gitz.headOkay(ctxz, part)) { try facts.append(ctxz.allo, cx.mkfa("encr", .fail, "the new bundle has no age header: not committed")); return false; }
try std.Io.Dir.cwd().rename(part, std.Io.Dir.cwd(), bund, ctxz.iozz);
return gitz.gitStep(ctxz, facts, "stag", &.{ "add", "--", name });
}
pub fn farCommit(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), keys: Keys, farz: Farz, newf: *const gitz.Bund) !bool {
const names = if (farz.full and farz.head != null) try namesAt(ctxz, "HEAD") else &.{};
const ours = (try mergeTips(ctxz, facts, farz)) orelse return false;
var wrot: usize = 0;
for (try unitsOf(ctxz.allo, &.{ &farz.bund, newf }, names)) |unit| {
const next = try unitText(ctxz.allo, newf, unit);
if (!farz.full and std.mem.eql(u8, next.sign, (try unitText(ctxz.allo, &farz.bund, unit)).sign)) continue;
if (!(try unitWrit(ctxz, facts, keys, unit, next.tar))) return false;
wrot += 1;
}
if (wrot == 0 and !ours) return true;
const scnz = (try ctxz.tool(&.{ "gitleaks", "dir", "--redact", "--no-banner", "--exit-code", CF.leak, try gitz.gitdPath(ctxz) }, &.{})) orelse { try facts.append(ctxz.allo, cx.mkfa("scan", .bloc, "gitleaks absent: data sync stopped, nothing committed")); return false; };
if (scnz.code != 0) { try facts.append(ctxz.allo, cx.mkfa("scan", .fail, "leak scan of the data repo failed: stopped, nothing committed")); return false; }
try facts.append(ctxz.allo, cx.mkfa("bund", .okay, try std.fmt.allocPrint(ctxz.allo, "{d} bundle(s) rewritten", .{wrot})));
return gitz.gitStep(ctxz, facts, "comm", &.{ "-c", "commit.gpgsign=false", "commit", "-q", "-m", try std.fmt.allocPrint(ctxz.allo, "part {s}", .{ctxz.devi}) });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
