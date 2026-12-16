// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Vault git + age helpers: paths, refs, bundle in/out
// Flo: paths from home > git -C encr calls > read bundle at a rev (cat-file > age -d to stdout > untar) > build bundle (files + .sync-move) > age -e via secr temp > age header check > rename in
// I/O: Ctxz > paths, revs, tar entries, facts; plain text only under secr, encr gets age files only
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const fcts = @import("ob-fact-rept.zig");
const runm = @import("ru-cmdz-runn.zig");
const tarz = @import("ut-tarz-pack.zig");
const plan = @import("ru-vaul-plan.zig");
const disk = @import("ru-vaul-disk.zig");
pub const CF = .{ .head = "age-encryption.org/v1\n", .tomb = ".sync-move", .attn = ".gitattributes", .attr = "*.age -delta binary\n", .mani = "mani.txt", .ptar = "push.tar", .fage = "vaul-far.age", .part = ".part", .maxz = 256 * 1024 * 1024 };
pub const Bund = struct { files: std.StringHashMap(tarz.Entr), tombs: []plan.Tomb };
pub fn gitdPath(ctxz: *const cx.Ctxz) ![]u8 { return std.fs.path.join(ctxz.allo, &.{ ctxz.home, ctxz.conf.vaul_gitd_name }); }
pub fn secrRoot(ctxz: *const cx.Ctxz) ![]u8 { return std.fs.path.join(ctxz.allo, &.{ ctxz.home, ctxz.conf.secr_home_loca }); }
pub fn idzzPath(ctxz: *const cx.Ctxz) ![]u8 { return std.fs.path.join(ctxz.allo, &.{ try secrRoot(ctxz), ctxz.conf.vaul_idzz_loca }); }
pub fn basePath(ctxz: *const cx.Ctxz, name: []const u8) ![]u8 { return std.fs.path.join(ctxz.allo, &.{ try secrRoot(ctxz), ctxz.conf.vaul_base_loca, name }); }
pub fn gitdFile(ctxz: *const cx.Ctxz, name: []const u8) ![]u8 { return std.fs.path.join(ctxz.allo, &.{ try gitdPath(ctxz), name }); }
pub fn exists(ctxz: *const cx.Ctxz, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(ctxz.iozz, path, .{}) catch return false; return true; }
pub fn git(ctxz: *const cx.Ctxz, args: []const []const u8) !?runm.Outp {
var argv: std.ArrayList([]const u8) = .empty;
try argv.appendSlice(ctxz.allo, &.{ "git", "-C", try gitdPath(ctxz) });
try argv.appendSlice(ctxz.allo, args);
return ctxz.tool(argv.items, &.{});
}
pub fn gitStep(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), name: []const u8, args: []const []const u8) !bool {
const outp = (try git(ctxz, args)) orelse { try facts.append(ctxz.allo, cx.mkfa(name, .bloc, "git absent")); return false; };
if (outp.code != 0) { try facts.append(ctxz.allo, cx.mkfa(name, .fail, try std.fmt.allocPrint(ctxz.allo, "exit {d}: {s}", .{ outp.code, cx.clip(cx.trim(if (outp.errz.len > 0) outp.errz else outp.outz)) }))); return false; }
return true;
}
pub fn revSha(ctxz: *const cx.Ctxz, rev: []const u8) !?[]const u8 {
const outp = (try git(ctxz, &.{ "rev-parse", "--verify", "-q", rev })) orelse return null;
if (outp.code != 0) return null;
const sha = cx.trim(outp.outz);
return if (sha.len == 0) null else sha;
}
pub fn isAnce(ctxz: *const cx.Ctxz, older: []const u8, newer: []const u8) !bool {
if (std.mem.eql(u8, older, newer)) return true;
const outp = (try git(ctxz, &.{ "merge-base", "--is-ancestor", older, newer })) orelse return false;
return outp.code == 0;
}
pub fn related(ctxz: *const cx.Ctxz, left: []const u8, rigt: []const u8) !bool {
if (std.mem.eql(u8, left, rigt)) return true;
const outp = (try git(ctxz, &.{ "merge-base", left, rigt })) orelse return true;
return outp.code != 1;
}
pub fn tipRef(ctxz: *const cx.Ctxz, remo: []const u8) ![]u8 { return std.fmt.allocPrint(ctxz.allo, "refs/remotes/{s}/{s}", .{ remo, ctxz.conf.vaul_bran_main }); }
pub fn headOkay(ctxz: *const cx.Ctxz, path: []const u8) bool {
const data = std.Io.Dir.cwd().readFileAlloc(ctxz.iozz, path, ctxz.allo, .limited(CF.maxz)) catch return false;
return std.mem.startsWith(u8, data, CF.head);
}
fn tombParse(allo: std.mem.Allocator, text: []const u8) ![]plan.Tomb {
var outz: std.ArrayList(plan.Tomb) = .empty;
var iter = std.mem.splitScalar(u8, text, '\n');
while (iter.next()) |line| {
var part = std.mem.splitScalar(u8, line, '\t');
const shaz = part.next() orelse continue;
const oldp = part.next() orelse continue;
const newp = part.next() orelse continue;
if (shaz.len != disk.CF.shal or !tarz.pathSafe(oldp) or (newp.len > 0 and !tarz.pathSafe(newp))) continue;
try outz.append(allo, .{ .shaz = shaz, .oldp = oldp, .newp = newp });
}
return outz.toOwnedSlice(allo);
}
pub fn bundRead(allo: std.mem.Allocator, data: []const u8) !Bund {
var files = std.StringHashMap(tarz.Entr).init(allo);
if (data.len == 0) return .{ .files = files, .tombs = &.{} };
var tombs: []plan.Tomb = &.{};
for (try tarz.unpack(allo, data)) |entr| { if (std.mem.eql(u8, entr.path, CF.tomb)) tombs = try tombParse(allo, entr.data) else try files.put(entr.path, entr); }
return .{ .files = files, .tombs = tombs };
}
fn lessEntr(_: void, left: tarz.Entr, rigt: tarz.Entr) bool { return std.mem.lessThan(u8, left.path, rigt.path); }
pub fn bundMake(allo: std.mem.Allocator, bund: *const Bund) ![]u8 {
var list: std.ArrayList(tarz.Entr) = .empty;
var vit = bund.files.valueIterator();
while (vit.next()) |entr| try list.append(allo, entr.*);
std.mem.sort(tarz.Entr, list.items, {}, lessEntr);
if (bund.tombs.len > 0) {
var text: std.ArrayList(u8) = .empty;
var newest: i64 = 0;
for (bund.tombs) |tomb| { try text.appendSlice(allo, tomb.shaz); try text.append(allo, '\t'); try text.appendSlice(allo, tomb.oldp); try text.append(allo, '\t'); try text.appendSlice(allo, tomb.newp); try text.append(allo, '\n'); }
for (list.items) |entr| newest = @max(newest, entr.mtim);
try list.append(allo, .{ .path = CF.tomb, .mtim = newest, .data = text.items });
}
return tarz.pack(allo, list.items);
}
pub fn bundAt(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), rev: []const u8) !?[]const u8 {
const spec = try std.fmt.allocPrint(ctxz.allo, "{s}:{s}", .{ rev, ctxz.conf.vaul_bund_name });
const have = (try git(ctxz, &.{ "cat-file", "-e", spec })) orelse { try facts.append(ctxz.allo, cx.mkfa("bund", .bloc, "git absent")); return null; };
if (have.code != 0) return "";
const blob = (try git(ctxz, &.{ "cat-file", "blob", spec })) orelse return null;
if (blob.code != 0 or !std.mem.startsWith(u8, blob.outz, CF.head)) { try facts.append(ctxz.allo, cx.mkfa("bund", .fail, try std.fmt.allocPrint(ctxz.allo, "{s} at {s} is not an age file: stopped, nothing written", .{ ctxz.conf.vaul_bund_name, cx.clip(rev) }))); return null; }
const dirz = try ctxz.dirzData();
try std.Io.Dir.cwd().createDirPath(ctxz.iozz, dirz);
const fage = try std.fs.path.join(ctxz.allo, &.{ dirz, CF.fage });
try std.Io.Dir.cwd().writeFile(ctxz.iozz, .{ .sub_path = fage, .data = blob.outz });
const decr = (try ctxz.tool(&.{ "age", "-d", "-i", try idzzPath(ctxz), fage }, &.{})) orelse { try facts.append(ctxz.allo, cx.mkfa("decr", .bloc, "age absent")); return null; };
if (decr.code != 0) { try facts.append(ctxz.allo, cx.mkfa("decr", .fail, try std.fmt.allocPrint(ctxz.allo, "cannot decrypt the bundle at {s} (wrong or lost key?): stopped, nothing written: {s}", .{ cx.clip(rev), cx.clip(cx.trim(decr.errz)) }))); return null; }
return decr.outz;
}
pub fn encWrit(ctxz: *const cx.Ctxz, facts: *std.ArrayList(fcts.Fact), data: []const u8) !bool {
const ptar = try basePath(ctxz, CF.ptar);
try disk.atomWrit(ctxz.allo, ctxz.iozz, ptar, data);
const bund = try gitdFile(ctxz, ctxz.conf.vaul_bund_name);
const part = try std.mem.concat(ctxz.allo, u8, &.{ bund, CF.part });
const encr = try ctxz.tool(&.{ "age", "-e", "-R", try gitdFile(ctxz, ctxz.conf.vaul_reci_name), "-o", part, ptar }, &.{});
try disk.atomWrit(ctxz.allo, ctxz.iozz, ptar, "");
const outp = encr orelse { try facts.append(ctxz.allo, cx.mkfa("encr", .bloc, "age absent")); return false; };
if (outp.code != 0) { try facts.append(ctxz.allo, cx.mkfa("encr", .fail, try std.fmt.allocPrint(ctxz.allo, "age failed: {s}", .{cx.clip(cx.trim(outp.errz))}))); return false; }
if (!headOkay(ctxz, part)) { try facts.append(ctxz.allo, cx.mkfa("encr", .fail, "the new bundle has no age header: not committed")); return false; }
try std.Io.Dir.cwd().rename(part, std.Io.Dir.cwd(), bund, ctxz.iozz);
try facts.append(ctxz.allo, cx.mkfa("encr", .okay, ""));
return true;
}
pub fn sizeOver(ctxz: *const cx.Ctxz) !?u64 {
const outp = (try git(ctxz, &.{ "count-objects", "-v" })) orelse return null;
if (outp.code != 0) return null;
var kibs: u64 = 0;
var iter = std.mem.splitScalar(u8, outp.outz, '\n');
while (iter.next()) |line| { const trim = cx.trim(line); inline for (.{ "size: ", "size-pack: " }) |pref| { if (std.mem.startsWith(u8, trim, pref)) kibs += std.fmt.parseInt(u64, trim[pref.len..], 10) catch 0; } }
const byts = kibs * 1024;
return if (byts > ctxz.conf.vaul_repo_maxz) byts else null;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
