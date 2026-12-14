// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: status: partners, groups, today's sends; read-only
// Flo: each partner (or --part) > count list groups > count today's sends > print
// I/O: Ctx > lines or one JSON document on stdout
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const load = @import("ru-post-load.zig"); const plan = @import("ru-post-plan.zig"); const sent = @import("st-post-sent.zig"); const call = @import("nt-zaoa-call.zig");
const CF = .{ .list = "cf-grou-list.json", .dbnm = "st-post-rawz.db", .stop = "stop" };
pub const Row = struct { part_iden: []const u8, zalo_acct: []const u8, dirz: []const u8, groups: ?usize, sent_today: u32, stop_file: bool, self_chat: []const u8, phone_iden: []const u8, zaoa_token: []const u8, zaoa_ready: bool };
pub const Out = struct { ok: bool = true, cmd: []const u8 = "status", exit: u8 = 0, open_now: bool, partners: []const Row };
pub fn runz(ctx: *const ctxz.Ctx) !u8 {
if (ctx.args.part.len > 0 and cfgz.partOf(ctx.conf, ctx.args.part) == null) return error.NoPart;
const now = ctxz.nowMs(ctx); var rows: std.ArrayList(Row) = .empty;
for (ctx.conf.part_list) |part| { if (ctx.args.part.len > 0 and !std.mem.eql(u8, part.part_iden, ctx.args.part)) continue; const dirz = try ctxz.partDirz(ctx, part); const list = load.listRead(ctx.allo, ctx.iozz, try ctxz.joinz(ctx, dirz, CF.list)) catch |err3| if (err3 == error.NoList) null else return err3;
const dbzz = try ctxz.joinz(ctx, dirz, CF.dbnm); var today: u32 = 0; if (ctxz.have(ctx, dbzz)) { var store = try sent.Sent.read(dbzz, ctx.conf.busy_msec); defer store.close(); today = try store.partDay(plan.dayStart(ctx.conf, now)); }
const tokn = try call.tokenPath(ctx, part.part_iden);
try rows.append(ctx.allo, .{ .self_chat = part.self_chat, .phone_iden = part.phone_iden, .zaoa_token = tokn, .zaoa_ready = ctxz.have(ctx, tokn) and part.zaoa_auth.len > 0, .part_iden = part.part_iden, .zalo_acct = part.zalo_acct, .dirz = dirz, .groups = if (list) |one| one.len else null, .sent_today = today, .stop_file = ctxz.have(ctx, try ctxz.joinz(ctx, dirz, CF.stop)) }); }
const out: Out = .{ .open_now = plan.isOpen(ctx.conf, now), .partners = rows.items };
if (ctx.args.json) { try ctxz.json(ctx, out); return 0; }
try ctxz.outz(ctx, "posting hours {d}-{d}, {s} now · cap {d} group posts a day", .{ ctx.conf.hour_open, ctx.conf.hour_shut, if (out.open_now) "open" else "closed", ctx.conf.post_cap_dayz });
for (rows.items) |row| { const num = if (row.groups) |num| try std.fmt.allocPrint(ctx.allo, "{d} groups", .{num}) else "no group list"; try ctxz.outz(ctx, "{s} · account {s} · {s} · sent today {d}{s}\n  {s}", .{ row.part_iden, row.zalo_acct, num, row.sent_today, if (row.stop_file) " · STOP FILE" else "", row.dirz }); try ctxz.outz(ctx, "  clou sends to: {s} · prof phone: {s} · zaoa: {s} ({s})", .{ row.self_chat, if (row.phone_iden.len > 0) row.phone_iden else "not set", if (row.zaoa_ready) "ready" else "not set up", row.zaoa_token }); }
return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
