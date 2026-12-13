// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One run for one niche: every unsold product in pm-prod-mast > score each > order best first > live: save the whole ranking
// Flo: unsold list > pm product > score > sort > number 1..N > live: save ranking + runz row
// I/O: Ctx (paths, settings, niche, now) > Resu; sources only read; the rank DB changes only when live
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const pr = @import("st-pmzz-read.zig"); const sc = @import("ru-rank-scor.zig"); const st = @import("st-rank-sqli.zig");
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, live: bool, nowz: i64, nich: []const u8 = "cars" };
pub const Resu = struct { live: bool, ranked: usize = 0, note: []const u8 = "", rows: []const st.Rank = &.{}, out: []const u8 };
// best score first; same score = product id, so the order is stable
fn more(_: void, one: st.Rank, two: st.Rank) bool { if (one.scor != two.scor) return one.scor > two.scor; return std.mem.lessThan(u8, one.priv, two.priv); }
pub fn runzRun(ctx: Ctx) !Resu { const aa = ctx.allo; const nich = cfgz.nichGet(ctx.conf, ctx.nich) orelse return error.NoNich; var resu: Resu = .{ .live = ctx.live, .out = if (ctx.live) ctx.dirs.outz else "(dry-run, nothing saved)" };
// no source = keep the saved ranking as it is
var pmop = try pr.pmOpen(ctx.iozz, ctx.dirs.pmdb); defer if (pmop) |*db| db.close(); const db = if (pmop) |*one| one else { resu.note = "no pm-prod-mast DB for this niche"; return resu; };
var list: std.ArrayList(st.Rank) = .empty; for (try pr.itemList(aa, db)) |one| { const prod = try pr.prodOf(aa, db, one.priv); if (!prod.found) continue; const ss = try sc.scorOf(aa, prod, one.since, ctx.nowz, nich); try list.append(aa, .{ .priv = one.priv, .code = prod.code, .name = prod.name, .stat = one.stat, .scor = ss.scor, .whyz = ss.whyz }); }
std.mem.sort(st.Rank, list.items, {}, more); for (list.items, 1..) |*one, place| one.rank = @intCast(place); resu.rows = list.items; resu.ranked = list.items.len; if (list.items.len == 0) resu.note = "no unsold product in pm-prod-mast";
if (ctx.live) { try std.Io.Dir.cwd().createDirPath(ctx.iozz, ctx.dirs.data); var out = try st.Out.open(aa, ctx.dirs.outz); defer out.close(); try out.save(list.items, ctx.nowz); } return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
