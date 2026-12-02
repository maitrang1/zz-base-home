// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Login watch: is the browser profile still signed in to Better Stack
// Flo: live run: open the home page, read url + text > login page = DEAD, challenge = stop, else OK; no live flag: print the saved state only
// I/O: Ctx (caller) > exit 0 ok or unknown, 3 needs login; saved state + time in the state db; one alert per 6 hours
// ===================================================================
const std = @import("std"); const task = @import("ru-task-runn.zig"); const halt = @import("ru-safe-halt.zig"); const wait = @import("ru-wait-hand.zig"); const pace = @import("ru-huma-pace.zig");
const CF = .{ .stat = "alive_state", .when = "alive_at", .note = "alive_note", .poll = 2000, .wait = 30000, .minz = 10, .cool = 6 * 3600 * 1000 };
pub const OK: i64 = 1; pub const DEAD: i64 = 2;
pub fn markPut(ctx: *task.Ctx, state: i64) void { ctx.store.metaSet(CF.stat, state) catch {}; ctx.store.metaSet(CF.when, wait.realMs(ctx.iozz)) catch {}; }
pub fn coolOk(now: i64, noted: i64) bool { return noted > 0 and now - noted < CF.cool; }
fn tellDead(ctx: *task.Ctx) void { const now = wait.realMs(ctx.iozz); markPut(ctx, DEAD); if (coolOk(now, ctx.store.metaGet(CF.note) catch 0)) { task.say(ctx, "Better Stack needs login: run bs-bsta-webs login", .{}); return; } wait.notify(ctx, "tu needs you: log in to Better Stack (run: bs-bsta-webs login)"); ctx.store.metaSet(CF.note, now) catch {}; }
fn liveChek(ctx: *task.Ctx) !u8 { if (pace.quietNow(wait.realMs(ctx.iozz), ctx.conf.quie_zone_minu, ctx.conf.quie_hour_rang)) { task.say(ctx, "quiet hours, check skipped", .{}); return 0; } ctx.page.arm(ctx.conf.brow_time_seco * 1000); try ctx.page.navigate(ctx.aren, ctx.base); var spent: u64 = 0; while (spent <= CF.wait) : (spent += CF.poll) { ctx.page.arm(ctx.conf.brow_time_seco * 1000); const urlz = ctx.page.urlNow(ctx.aren) catch ""; const txt = ctx.page.textNow(ctx.aren) catch ""; if (txt.len >= CF.minz) { if (halt.check(urlz, txt, "")) |kind| { if (halt.isLogout(kind)) { tellDead(ctx); return 3; } if (halt.classOf(kind) == .unsafe) return error.Unsafe; return error.Halted; } markPut(ctx, OK); task.say(ctx, "logged in", .{}); return 0; } pace.nap(ctx.iozz, CF.poll, ctx.conf.time_scal_perc); } task.say(ctx, "unknown (page did not draw in time)", .{}); return 1; }
pub fn aliveRun(ctx: *task.Ctx) !u8 { if (ctx.mode == .live or ctx.mode == .force) return liveChek(ctx); const st = ctx.store.metaGet(CF.stat) catch 0; if (st == DEAD) { tellDead(ctx); return 3; } task.say(ctx, "login: {s}", .{if (st == OK) "ok" else "unknown (not checked yet)"}); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
