// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One run for one niche: every unsold product in pm-prod-mast > score each > order best first > live: save the whole ranking
// Flo: unsold list > pm product (+ photos still on disk from mb-medi-bund when redy_disk) > score + ready flag > sort > number 1..N > live: save ranking + runz row
// I/O: Ctx (paths, settings, niche, now) > Resu; sources only read; the rank DB changes only when live
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const pr = @import("st-pmzz-read.zig"); const sc = @import("ru-rank-scor.zig"); const st = @import("st-rank-sqli.zig"); const re = @import("ru-rank-redy.zig"); const mb = @import("st-mbzz-read.zig");
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, live: bool, nowz: i64, nich: []const u8 = "cars" };
pub const Resu = struct { live: bool, ranked: usize = 0, note: []const u8 = "", rows: []const st.Rank = &.{}, out: []const u8 };
// best score first; same score = first seen newest, then more photos, then product id, so the order is stable
const Cand = struct { rk: st.Rank, since: i64, medi: i64 };
fn more(_: void, one: Cand, two: Cand) bool { if (one.rk.scor != two.rk.scor) return one.rk.scor > two.rk.scor; if (one.since != two.since) return one.since > two.since; if (one.medi != two.medi) return one.medi > two.medi; return std.mem.lessThan(u8, one.rk.priv, two.rk.priv); }
pub fn runzRun(ctx: Ctx) !Resu { const aa = ctx.allo; const nich = cfgz.nichGet(ctx.conf, ctx.nich) orelse return error.NoNich; var resu: Resu = .{ .live = ctx.live, .out = if (ctx.live) ctx.dirs.outz else "(dry-run, nothing saved)" };
// no source = keep the saved ranking as it is
var pmop = try pr.pmOpen(ctx.iozz, ctx.dirs.pmdb); defer if (pmop) |*db| db.close(); const db = if (pmop) |*one| one else { resu.note = "no pm-prod-mast DB for this niche"; return resu; };
var mbop = if (nich.redy_disk) try mb.mbOpen(ctx.iozz, ctx.dirs.mbdb) else null; defer if (mbop) |*mdb| mdb.close(); if (nich.redy_disk and mbop == null) resu.note = "no mb-medi-bund DB: photos not checked on disk"; const have: ?mb.Set = if (mbop) |*mdb| try mb.diskSet(aa, mdb) else null;
var cand: std.ArrayList(Cand) = .empty; for (try pr.itemList(aa, db)) |one| { var prod = try pr.prodOf(aa, db, one.priv); if (!prod.found) continue; if (have) |set| { var onzz: i64 = 0; for (try pr.hashOf(aa, db, one.priv)) |hsh| { if (set.contains(hsh)) onzz += 1; } prod.disk = onzz; } const ss = try sc.scorOf(aa, prod, one.since, ctx.nowz, nich); const rd = try re.redyOf(aa, prod, nich); try cand.append(aa, .{ .rk = .{ .priv = one.priv, .code = prod.code, .name = prod.name, .stat = one.stat, .scor = ss.scor, .whyz = ss.whyz, .redy = rd.redy, .miss = rd.miss }, .since = one.since, .medi = prod.medi }); }
std.mem.sort(Cand, cand.items, {}, more); var list: std.ArrayList(st.Rank) = .empty; for (cand.items, 1..) |one, place| { var row = one.rk; row.rank = @intCast(place); try list.append(aa, row); } resu.rows = list.items; resu.ranked = list.items.len; if (list.items.len == 0) resu.note = "no unsold product in pm-prod-mast";
if (ctx.live) { try std.Io.Dir.cwd().createDirPath(ctx.iozz, ctx.dirs.data); var out = try st.Out.open(aa, ctx.dirs.outz); defer out.close(); try out.save(list.items, ctx.nowz); } return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
