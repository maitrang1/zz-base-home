// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One alert run: read new hb-apps-stat events, one incident per red thing (repeats = hits), one open alert (debounced, quiet hours), one close alert, one escalation when it stays red; a red that clears before its open alert is due sends nothing
// Flo: cursor > hb events after it > redz: open or hit; gren/gone: close (skip the waiting open alert, or a close alert) > escalate > release due alerts > cursor > commit (live) or rollback
// I/O: Ctx > Resu; hb DB read-only; our DB written only when live
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const st = @import("st-aler-sqli.zig"); const hb = @import("st-hbev-read.zig"); const qt = @import("ru-quie-time.zig");
const CF = .{ .memz = ":memory:", .mins = 60_000 };
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, live: bool, nowz: i64 };
pub const Resu = struct { evnt: usize = 0, open: usize = 0, hits: usize = 0, clos: usize = 0, skip: usize = 0, esca: usize = 0, redy: i64 = 0, curs: i64 = 0, out: []const u8 = "" };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn eq(one: []const u8, two: []const u8) bool { return std.mem.eql(u8, one, two); }
fn outOpen(ctx: Ctx) !st.Out { if (ctx.live) try std.Io.Dir.cwd().createDirPath(ctx.iozz, ctx.dirs.data); return st.Out.open(ctx.allo, if (ctx.live or fileHas(ctx.iozz, ctx.dirs.outz)) ctx.dirs.outz else CF.memz); }
fn due(ctx: Ctx, made: i64, dbnc: u32) i64 { return qt.dueOf(made, dbnc, ctx.conf.utcz_mins, ctx.conf.quie_from, ctx.conf.quie_toto); }
fn mins(from: i64, toto: i64) i64 { return @divFloor(@max(toto - from, 0), CF.mins); }
fn redz(ctx: Ctx, out: *st.Out, ev: hb.Ev, resu: *Resu) !void { if (try out.incdFind(ctx.allo, ev.kind, ev.name)) |found| { var one = found; one.hits += 1; one.last = ev.made; one.note = ev.note; try out.incdSave(one); resu.hits += 1; return; } const iden = try out.incdAdd(.{ .kind = ev.kind, .name = ev.name, .note = ev.note, .open = ev.made, .last = ev.made }); try out.alerAdd(iden, "open", try std.fmt.allocPrint(ctx.allo, "RED {s} {s}: {s}", .{ ev.kind, ev.name, ev.note }), "wait", ev.made, due(ctx, ev.made, ctx.conf.dbnc_mins)); resu.open += 1; }
// green or gone: close; an open alert still waiting is skipped with no close alert (nobody heard of it)
fn clos(ctx: Ctx, out: *st.Out, ev: hb.Ev, resu: *Resu) !void { var one = (try out.incdFind(ctx.allo, ev.kind, ev.name)) orelse return; one.stat = "clos"; one.last = ev.made; one.clos = ev.made; try out.incdSave(one); resu.clos += 1; if (try out.alerWait(one.iden)) |rowi| { try out.alerSet(rowi, "skip"); resu.skip += 1; return; } try out.alerAdd(one.iden, "clos", try std.fmt.allocPrint(ctx.allo, "OK again: {s} {s} ({s}, red {d} min)", .{ ev.kind, ev.name, if (eq(ev.stat, "gone")) "removed from the board" else "green", mins(one.open, ev.made) }), "wait", ev.made, due(ctx, ev.made, 0)); }
fn esca(ctx: Ctx, out: *st.Out, resu: *Resu) !void { if (ctx.conf.esca_mins == 0) return; for (try out.incdEsca(ctx.allo, ctx.nowz - @as(i64, ctx.conf.esca_mins) * CF.mins)) |found| { var one = found; one.esca = 1; try out.incdSave(one); try out.alerAdd(one.iden, "esca", try std.fmt.allocPrint(ctx.allo, "STILL RED {d} min: {s} {s}: {s} ({d} checks)", .{ mins(one.open, ctx.nowz), one.kind, one.name, one.note, one.hits }), "wait", ctx.nowz, due(ctx, ctx.nowz, 0)); resu.esca += 1; } }
pub fn runzRun(ctx: Ctx) !Resu { var resu: Resu = .{ .out = ctx.dirs.outz }; var hbdb = try hb.hbOpen(ctx.iozz, ctx.dirs.hbdb); defer hbdb.close(); var out = try outOpen(ctx); defer out.close(); try out.begin(); errdefer out.rollback(); const curs = std.fmt.parseInt(i64, try out.metaGet(ctx.allo, "hb_rowi"), 10) catch 0; resu.curs = curs;
for (try hb.evList(ctx.allo, &hbdb, curs)) |ev| { if (eq(ev.stat, "redz")) try redz(ctx, &out, ev, &resu) else try clos(ctx, &out, ev, &resu); resu.evnt += 1; resu.curs = ev.rowi; }
try esca(ctx, &out, &resu); resu.redy = try out.alerFree(ctx.nowz); try out.metaSet("hb_rowi", try std.fmt.allocPrint(ctx.allo, "{d}", .{resu.curs})); if (ctx.live) try out.commit() else out.rollback(); return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
