// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One run for one niche: the products pr-prod-rank picked > those without SEO text yet > per product build title, description, tags, chapters from its Short copy (de-desc-gene) and pm facts > live: save at most run_maxz rows (once per pick: a newer pick rewrites the text)
// Flo: picks > ledger says done? > copy + product > seozOf > live: save > runz row
// I/O: Ctx (paths, settings, now) > Resu; sources only read; the SEO DB changes only when live
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rf = @import("st-rfzz-read.zig"); const de = @import("st-dezz-read.zig"); const pm = @import("st-pmzz-read.zig"); const tx = @import("ru-seoz-text.zig"); const st = @import("st-seoz-sqli.zig");
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, live: bool, nowz: i64 };
// stat: made (built; saved when live) | wait (over run_maxz) | skip (whyz says why) | done (saved since its latest pick)
pub const Item = struct { code: []const u8, name: []const u8, stat: []const u8, whyz: []const u8 = "", titl: []const u8 = "", desc: []const u8 = "", tags: []const []const u8 = &.{}, chap: []const []const u8 = &.{} };
pub const Resu = struct { live: bool, picks: usize = 0, todo: usize = 0, made: usize = 0, skip: usize = 0, items: []const Item = &.{}, out: []const u8 };
fn fileHas(ctx: Ctx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(ctx.iozz, path, .{}) catch return false; return true; }
pub fn runzRun(ctx: Ctx) !Resu { const aa = ctx.allo; var resu: Resu = .{ .live = ctx.live, .out = if (ctx.live) ctx.dirs.outz else "(dry-run, nothing saved)" }; const picks = try rf.pickList(aa, ctx.iozz, ctx.dirs.rfdb); resu.picks = picks.len;
var dedb = try de.deOpen(ctx.iozz, ctx.dirs.dedb); defer if (dedb) |*db| db.close(); var pmdb = try pm.pmOpen(ctx.iozz, ctx.dirs.pmdb); defer if (pmdb) |*db| db.close(); var outo: ?st.Out = null; defer if (outo) |*out| out.close(); if (ctx.live) { try std.Io.Dir.cwd().createDirPath(ctx.iozz, ctx.dirs.data); outo = try st.Out.open(aa, ctx.dirs.outz); } else if (fileHas(ctx, ctx.dirs.outz)) outo = try st.Out.openRo(ctx.dirs.outz);
var items: std.ArrayList(Item) = .empty; for (picks) |one| { var item: Item = .{ .code = one.code, .name = one.name, .stat = "made" }; if (outo) |*out| { if (try out.seoMade(one.priv)) |made| { if (made >= one.made) { item.stat = "done"; try items.append(aa, item); continue; } item.whyz = "picked again: text rewritten"; } } resu.todo += 1;
const copy = if (dedb) |*db| try de.copyOf(aa, db, one.priv, ctx.conf.copy_chan) else de.Copy{}; if (!copy.found) { item.stat = "skip"; item.whyz = "no copy on the Short channel yet"; resu.skip += 1; try items.append(aa, item); continue; }
if (resu.made >= ctx.conf.run_maxz) { item.stat = "wait"; item.whyz = "over the texts-per-run cap (run_maxz)"; try items.append(aa, item); continue; } const prod = if (pmdb) |*db| try pm.prodOf(aa, db, one.priv) else pm.Prod{}; const sz = try tx.seozOf(aa, copy, prod, one.name, ctx.conf); item.titl = sz.titl; item.desc = sz.desc; item.tags = sz.tags; item.chap = sz.chap; resu.made += 1;
if (outo != null and ctx.live) try outo.?.seoAdd(.{ .priv = one.priv, .code = one.code, .titl = sz.titl, .desc = sz.desc, .tags = try std.json.Stringify.valueAlloc(aa, sz.tags, .{}), .chap = try std.json.Stringify.valueAlloc(aa, sz.chap, .{}), .made = ctx.nowz }); try items.append(aa, item); }
resu.items = items.items; if (outo != null and ctx.live) try outo.?.runzAdd(ctx.nowz, resu.picks, resu.todo, resu.made, resu.skip); return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
