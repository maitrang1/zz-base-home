// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: prof: post to the personal Zalo diary through the partner's phone
// Flo: inputs > claim check > dry: print | try: fill, stop before post | live: lock, cap, pend, post, log
// I/O: Ctx > adb phone actions, prof log, report on stdout, exit 0 1 2 4
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const grou = @import("ct-comm-grou.zig"); const plan = @import("ru-post-plan.zig"); const sent = @import("st-post-sent.zig"); const lock = @import("ru-lock-main.zig"); const flow = @import("ru-diar-flow.zig"); const andr = @import("nt-andr-call.zig"); const tree = @import("ru-andr-tree.zig");
const CF = .{ .dbnm = "st-prof-rawz.db", .grou = "diary", .item = "post" };
pub const Out = struct { ok: bool = true, cmd: []const u8 = "prof", exit: u8 = 0, dry_run: bool, post: []const u8, state: []const u8, items: usize, today: u32, cap: u32 };
fn phoneOf(ctx: *const ctxz.Ctx, part: cfgz.Part) !andr.Andr { if (part.phone_iden.len == 0) return error.NoPhone; return .{ .allo = ctx.allo, .iozz = ctx.iozz, .exec = ctx.conf.andr_exec, .seri = part.phone_iden, .secs = ctx.conf.runz_secs_maxz }; }
// what the phone shows now; taps nothing
fn probe(ctx: *const ctxz.Ctx, part: cfgz.Part) !u8 { const phone = try phoneOf(ctx, part); try phone.start(); const xml = try phone.screen() orelse return error.ScreenLost; for (try tree.parse(ctx.allo, xml)) |node| { if (node.text.len == 0 and node.desc.len == 0 and node.iden.len == 0) continue; try ctxz.outz(ctx, "{d},{d}  text=\"{s}\"  desc=\"{s}\"  id={s}", .{ node.x, node.y, node.text, node.desc, node.iden }); } return 0; }
const Mark = struct { store: *sent.Sent, post: []const u8, now: i64, fn pend(hand: *anyopaque) anyerror!void { const self: *Mark = @ptrCast(@alignCast(hand)); try self.store.add(self.post, CF.grou, CF.item, "pend", self.now); } };
fn report(ctx: *const ctxz.Ctx, out: Out) !u8 { if (ctx.args.json) { try ctxz.json(ctx, out); return out.exit; } try ctxz.outz(ctx, "diary post {s} · {s} · items {d} · today {d}/{d}{s}", .{ out.post, out.state, out.items, out.today, out.cap, if (out.dry_run) " · nothing posted (--try rehearses on the phone, --live posts)" else "" }); return out.exit; }
pub fn runz(ctx: *const ctxz.Ctx) !u8 {
if (ctx.args.part.len == 0 or (ctx.args.live and ctx.args.tryz)) return error.BadUsage; const part = cfgz.partOf(ctx.conf, ctx.args.part) orelse return error.NoPart; if (ctx.args.probe) return probe(ctx, part);
const post = try grou.postOf(ctx, part.part_iden); try grou.claims(ctx, post.texts); const now = ctxz.nowMs(ctx); const text = if (post.texts.len == 0) "" else post.texts[plan.variOf(ctx.conf, now, 0, post.texts.len)];
const dirz = try ctxz.partDirz(ctx, part); const dbzz = try ctxz.joinz(ctx, dirz, CF.dbnm); const act = ctx.args.live or ctx.args.tryz;
if (act) try std.Io.Dir.cwd().createDirPath(ctx.iozz, dirz); var held: ?lock.Lock = null; defer if (held) |*one| one.release(); if (act) held = try lock.take(ctx.allo, ctx.iozz, dirz);
var store: ?sent.Sent = if (ctx.args.live) try sent.Sent.open(ctx.allo, dbzz, ctx.conf.busy_msec) else if (ctxz.have(ctx, dbzz)) try sent.Sent.read(dbzz, ctx.conf.busy_msec) else null; defer if (store) |*one| one.close();
var out: Out = .{ .dry_run = !ctx.args.live, .post = post.id, .state = "ready", .items = post.items.len, .today = 0, .cap = ctx.conf.prof_cap_dayz };
if (store) |*sto| { out.today = try sto.grouDay(CF.grou, plan.dayStart(ctx.conf, now)); if (!ctx.args.again) { if (try sto.pending(post.id)) return error.Unsure; if (try sto.done(post.id, CF.grou, CF.item, 0)) out.state = "done"; } }
if (std.mem.eql(u8, out.state, "ready") and out.today >= ctx.conf.prof_cap_dayz) { out.state = "cap"; if (act) { out.ok = false; out.exit = 4; } }
if (!act or !std.mem.eql(u8, out.state, "ready")) return report(ctx, out);
if (ctx.args.live and ctx.args.again) try store.?.unpend(post.id);
var mark: Mark = .{ .store = if (store) |*one| one else undefined, .post = post.id, .now = now };
var job: flow.Job = .{ .ctx = ctx, .phone = try phoneOf(ctx, part), .dirz = dirz, .text = text, .medi = post.medi, .live = ctx.args.live, .mark = if (ctx.args.live) Mark.pend else null, .hand = &mark };
switch (try flow.drive(&job)) { .tried => out.state = "tried", .posted => { try store.?.unpend(post.id); try store.?.add(post.id, CF.grou, CF.item, "sent", now); out.state = "posted"; out.today += 1; }, .unsure => return error.Unsure }
return report(ctx, out); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
