// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One run for one niche: products live on Marketplace (pp-post-send sent on shor) still for sale in pm-prod-mast > score each > in the open slot pick the best not yet picked, up to slot_maxz per slot and day_maxz per day; live saves the picks (once per product)
// Flo: live list > pm product (gone/sold/hide/mrgd = out) > score + sort > open slot? > room = caps - picks already made > best unpicked > live: save picks + runz row
// I/O: Ctx (paths, settings, now) > Resu; sources only read; the pick DB changes only when live
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const pp = @import("st-ppzz-read.zig"); const pr = @import("st-pmzz-read.zig"); const sc = @import("ru-rank-scor.zig"); const st = @import("st-rank-sqli.zig");
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, live: bool, nowz: i64 };
// pick: true = chosen this run; done = picked in an earlier run (never again)
pub const Cand = struct { priv: []const u8, code: []const u8, name: []const u8, scor: i64, whyz: []const u8, done: bool = false, pick: bool = false };
pub const Resu = struct { live: bool, live_cntz: usize = 0, outz_cntz: usize = 0, dayz: []const u8 = "", slot: i64 = -1, room: i64 = 0, note: []const u8 = "", cands: []const Cand = &.{}, picks: usize = 0, out: []const u8 };
fn eq(one: []const u8, two: []const u8) bool { return std.mem.eql(u8, one, two); }
fn isOut(stat: []const u8) bool { for ([_][]const u8{ "sold", "gone", "hide", "mrgd" }) |one| { if (eq(stat, one)) return true; } return false; }
fn more(_: void, one: Cand, two: Cand) bool { if (one.scor != two.scor) return one.scor > two.scor; return std.mem.lessThan(u8, one.priv, two.priv); }
pub fn candList(ctx: Ctx, resu: *Resu) ![]Cand { const aa = ctx.allo; const lives = try pp.liveList(aa, ctx.iozz, ctx.dirs.ppdb); resu.live_cntz = lives.len; var pmop = try pr.pmOpen(ctx.iozz, ctx.dirs.pmdb); defer if (pmop) |*db| db.close(); var outp: std.ArrayList(Cand) = .empty; const db = if (pmop) |*one| one else { if (lives.len > 0) resu.note = "no pm-prod-mast DB for this niche"; resu.outz_cntz = lives.len; return outp.items; };
for (lives) |one| { const prod = try pr.prodOf(aa, db, one.priv); if (!prod.found or isOut(prod.stat)) { resu.outz_cntz += 1; continue; } const ss = try sc.scorOf(aa, prod, one.sent, ctx.nowz, ctx.conf.fres_days, ctx.conf.pric_band); try outp.append(aa, .{ .priv = one.priv, .code = prod.code, .name = prod.name, .scor = ss.scor, .whyz = ss.whyz }); } std.mem.sort(Cand, outp.items, {}, more); return outp.items; }
fn fileHas(ctx: Ctx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(ctx.iozz, path, .{}) catch return false; return true; }
pub fn runzRun(ctx: Ctx) !Resu { const aa = ctx.allo; var resu: Resu = .{ .live = ctx.live, .out = if (ctx.live) ctx.dirs.outz else "(dry-run, nothing saved)" }; const cands = try candList(ctx, &resu); resu.cands = cands; const slot = try sc.slotNow(aa, ctx.nowz, ctx.conf.utcz_mins, ctx.conf.slot_list);
var outo: ?st.Out = null; defer if (outo) |*out| out.close(); if (ctx.live) { try std.Io.Dir.cwd().createDirPath(ctx.iozz, ctx.dirs.data); outo = try st.Out.open(aa, ctx.dirs.outz); } else if (fileHas(ctx, ctx.dirs.outz)) outo = try st.Out.open(aa, ctx.dirs.outz);
if (outo) |*out| { for (cands) |*one| one.done = try out.pickHas(one.priv); } const sl = slot orelse { if (resu.note.len == 0) resu.note = "no pick slot open yet today"; return finish(ctx, &resu, &outo); }; resu.dayz = sl.dayz; resu.slot = sl.hour;
var slotUsed: i64 = 0; var dayUsed: i64 = 0; if (outo) |*out| { slotUsed = try out.slotCount(sl.dayz, sl.hour); dayUsed = try out.dayCount(sl.dayz); } resu.room = @max(0, @min(@as(i64, ctx.conf.slot_maxz) - slotUsed, @as(i64, ctx.conf.day_maxz) - dayUsed));
var left = resu.room; for (cands) |*one| { if (left <= 0) break; if (one.done) continue; one.pick = true; left -= 1; resu.picks += 1; if (outo != null and ctx.live) try outo.?.pickAdd(.{ .priv = one.priv, .code = one.code, .name = one.name, .dayz = sl.dayz, .slot = sl.hour, .scor = one.scor, .whyz = one.whyz, .made = ctx.nowz }); }
if (resu.note.len == 0) { if (cands.len == 0) resu.note = "no product live on Marketplace yet" else if (resu.room == 0) resu.note = "this slot or day is full" else if (resu.picks == 0) resu.note = "every live product was picked before"; } return finish(ctx, &resu, &outo); }
fn finish(ctx: Ctx, resu: *Resu, outo: *?st.Out) !Resu { if (ctx.live) { if (outo.*) |*out| try out.runzAdd(ctx.nowz, true, resu.cands.len, resu.picks); } return resu.*; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
