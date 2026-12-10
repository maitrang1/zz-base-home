// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One link run (DB only, no network): mirror pb-prod-bund's bundles and attach each media member to its Zalo links, one row per media item
// Flo: open sources > our DB (memory copy on a first dry-run) > guard niche > BEGIN > bundles (media owner: itself, or the original for a repost with none) > members > Zalo links per member > rows pb dropped get here=0 / memb=0 > cursor note > commit (live) or rollback
// I/O: Args (caller) > Repo counts; our DB changes only when live; sources never
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const sr = @import("st-srcz-read.zig"); const ob = @import("st-medi-sqli.zig");
const CF = .{ .kprf = "prof", .krow = "bund_rowi", .memz = ":memory:" };
pub const Args = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, nich: []const u8, live: bool };
pub const Repo = struct { nich: []const u8, live: bool, bund_rowi: []const u8 = "", bund: u32 = 0, bund_new: u32 = 0, bund_upd: u32 = 0, bund_off: u32 = 0, noca: u32 = 0, repo_borr: u32 = 0, memb: u32 = 0, medi_new: u32 = 0, medi_upd: u32 = 0, medi_off: u32 = 0, nolk: u32 = 0, recl: u32 = 0, out: []const u8 = "" };
const Seen = std.StringHashMapUnmanaged(void);
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn keyOf(allo: std.mem.Allocator, acct: []const u8, thre: []const u8, mess: []const u8, seqn: i64) ![]const u8 { return std.fmt.allocPrint(allo, "{s}\x00{s}\x00{s}\x00{d}", .{ acct, thre, mess, seqn }); }
// a dry-run never creates or migrates our DB: an existing one is opened and rolled back, a missing one is a memory copy; an older schema is upgraded only by a live run, a newer one or a foreign file is refused
pub fn outOpen(allo: std.mem.Allocator, iozz: std.Io, outz: [:0]const u8, live: bool) !ob.Out { const have = fileHas(iozz, outz); if (have) { var peek = sq.Db.openRo(outz) catch return error.OutSchema; const ver = peek.verGet() catch 0; peek.close(); if (ver < 1 or ver > ob.STEP.len or (ver < ob.STEP.len and !live)) return error.OutSchema; } if (live) { try std.Io.Dir.cwd().createDirPath(iozz, std.fs.path.dirname(outz) orelse "."); } if (live or have) return ob.Out.open(allo, outz) catch error.OutSchema; return ob.Out.open(allo, CF.memz); }
fn bundDo(a: Args, srcz: *sr.Srcz, out: *ob.Out, repo: *Repo) !void { var seen: Seen = .empty; for (try srcz.bundList(a.allo)) |one| { try seen.put(a.allo, one.iden, {}); repo.bund += 1; const borr = one.ownz == 0 and one.repo.len > 0; if (borr) repo.repo_borr += 1; if (std.mem.eql(u8, one.stat, "noca")) repo.noca += 1;
switch (try out.bundUp(.{ .iden = one.iden, .acct = one.acct, .thre = one.thre, .from = one.from, .frst = one.frst, .last = one.last, .stat = one.stat, .repo = one.repo, .medi = if (borr) one.repo else one.iden, .list = std.mem.eql(u8, one.stat, "done") })) { .new => repo.bund_new += 1, .upd => repo.bund_upd += 1, .same => {} } }
for (try out.bundIds(a.allo)) |iden| { if (seen.contains(iden)) continue; try out.bundOff(iden); repo.bund_off += 1; } }
fn membDo(a: Args, srcz: *sr.Srcz, out: *ob.Out, repo: *Repo) !void { var seen: Seen = .empty; for (try srcz.membList(a.allo)) |one| { repo.memb += 1; if (one.recl) repo.recl += 1; const kind = try srcz.kindGet(one.acct, one.thre, one.mess); const lnks = try srcz.linkList(a.allo, one.acct, one.thre, one.mess); if (lnks.len == 0) { repo.nolk += 1; continue; }
for (lnks) |lnk| { try seen.put(a.allo, try keyOf(a.allo, one.acct, one.thre, one.mess, lnk.seqn), {}); switch (try out.mediUp(.{ .key = .{ .acct = one.acct, .thre = one.thre, .mess = one.mess, .seqn = lnk.seqn }, .bund = one.bund, .kind = kind, .time = one.time, .urlz = lnk.urlz, .name = lnk.name, .recl = one.recl })) { .new => repo.medi_new += 1, .upd => repo.medi_upd += 1, .same => {} } } }
for (try out.mediIds(a.allo)) |key| { if (seen.contains(try keyOf(a.allo, key.acct, key.thre, key.mess, key.seqn))) continue; try out.mediOff(key); repo.medi_off += 1; } }
pub fn linkRun(a: Args) !Repo { try cfgz.nichFind(a.conf, a.nich); var repo: Repo = .{ .nich = a.nich, .live = a.live, .out = a.dirs.outz }; var srcz = try sr.Srcz.open(a.iozz, a.dirs.bunz, a.dirs.srcz); defer srcz.close(); const prfb = try srcz.bundMeta(a.allo, CF.kprf); if (prfb.len > 0 and !std.mem.eql(u8, prfb, a.nich)) return error.BundSchema; repo.bund_rowi = try srcz.bundMeta(a.allo, "rowi");
var out = try outOpen(a.allo, a.iozz, a.dirs.outz, a.live); defer out.close(); const prof = try out.metGet(a.allo, CF.kprf); if (prof.len > 0 and !std.mem.eql(u8, prof, a.nich)) return error.OutSchema;
try out.begin(); errdefer out.rollback(); if (prof.len == 0) try out.metSet(CF.kprf, a.nich); try bundDo(a, &srcz, &out, &repo); try membDo(a, &srcz, &out, &repo); try out.metSet(CF.krow, if (repo.bund_rowi.len > 0) repo.bund_rowi else "0");
if (a.live) try out.commit() else out.rollback(); return repo; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
