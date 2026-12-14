// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: zaoa: publish one Official Account article
// Flo: inputs > claim check > build > dry: show | live: mark pending, create, verify, log
// I/O: Ctx > Zalo OA API, zaoa log, report on stdout, exit 0 1 4
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const load = @import("ru-post-load.zig"); const plan = @import("ru-post-plan.zig"); const grou = @import("ct-comm-grou.zig"); const body = @import("ru-zaoa-body.zig"); const call = @import("nt-zaoa-call.zig"); const sent = @import("st-post-sent.zig"); const lock = @import("ru-lock-main.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .dbnm = "st-zaoa-rawz.db", .grou = "oa", .item = "article", .tries = 3 };
pub const Out = struct { ok: bool = true, cmd: []const u8 = "zaoa", exit: u8 = 0, dry_run: bool, post: []const u8, state: []const u8, title: []const u8, paragraphs: usize, images: usize, article_id: []const u8 = "" };
const Data = struct { token: []const u8 = "", id: []const u8 = "" };
const Repl = struct { @"error": i64 = -1, message: []const u8 = "", data: Data = .{} };
fn replOf(allo: std.mem.Allocator, text: []const u8) ?Repl { return std.json.parseFromSliceLeaky(Repl, allo, text, .{ .allocate = .alloc_always, .ignore_unknown_fields = true }) catch null; }
fn verify(ctx: *const ctxz.Ctx, heads: []const std.http.Header, token: []const u8) []const u8 { const req = std.json.Stringify.valueAlloc(ctx.allo, .{ .token = token }, .{}) catch return ""; var num: u32 = 0; while (num < CF.tries) : (num += 1) { if (ctx.conf.zaoa_wait_secs > 0) std.Io.sleep(ctx.iozz, .fromSeconds(ctx.conf.zaoa_wait_secs), .awake) catch {}; const got = call.post(ctx.iozz, ctx.conf.zaoa_veri_urlz, "application/json", heads, req, ctx.conf.zaoa_tmoz_secs) catch continue; const repl = replOf(ctx.allo, got.body) orelse continue; if (repl.@"error" == 0 and repl.data.id.len > 0) return repl.data.id; } return ""; }
// pending goes to disk before the call: a lost answer can never post twice by itself
fn publish(ctx: *const ctxz.Ctx, part: cfgz.Part, store: *sent.Sent, id: []const u8, json: []const u8) ![]const u8 { const tokn = try call.access(ctx, part.part_iden); const heads = try ctx.allo.dupe(std.http.Header, &.{.{ .name = "access_token", .value = tokn }}); try store.unpend(id); try store.add(id, CF.grou, CF.item, "pend", ctxz.nowMs(ctx));
const got = call.post(ctx.iozz, ctx.conf.zaoa_crea_urlz, "application/json", heads, json, ctx.conf.zaoa_tmoz_secs) catch return error.Unsure; const repl = replOf(ctx.allo, got.body) orelse return error.Unsure; if (got.code != 200) return error.Unsure;
if (repl.@"error" != 0) { try store.unpend(id); var buf: [200]u8 = undefined; logz.logz("zaoa", .warn, std.fmt.bufPrint(&buf, "Zalo error {d}: {s}", .{ repl.@"error", repl.message[0..@min(repl.message.len, 150)] }) catch "Zalo error", "", ""); return error.OaReject; }
try store.add(id, CF.grou, CF.item, "sent", ctxz.nowMs(ctx)); try store.unpend(id); return verify(ctx, heads, repl.data.token); }
pub fn runz(ctx: *const ctxz.Ctx) !u8 {
if (ctx.args.part.len == 0 or ctx.args.text.len == 0) return error.BadUsage; const part = cfgz.partOf(ctx.conf, ctx.args.part) orelse return error.NoPart; if (part.zaoa_auth.len == 0) return error.NoAuthor;
const texts = try load.textRead(ctx.allo, ctx.iozz, ctx.args.text, ctx.conf.text_byte_maxz); const text = texts[plan.variOf(ctx.conf, ctxz.nowMs(ctx), 0, texts.len)]; if (ctx.args.medi.len > ctx.conf.medi_maxz) return error.BadLink; const arti = try body.build(ctx.allo, text, ctx.args.medi, part.zaoa_auth, ctx.conf.zaoa_stat); try grou.claims(ctx, &.{text});
const id = body.postId(part.part_iden, text, ctx.args.medi); const dirz = try ctxz.partDirz(ctx, part); const dbzz = try ctxz.joinz(ctx, dirz, CF.dbnm); var out: Out = .{ .dry_run = !ctx.args.live, .post = &id, .state = "send", .title = arti.title, .paragraphs = arti.paragraphs, .images = arti.images };
var held: ?lock.Lock = null; defer if (held) |*one| one.release(); if (ctx.args.live) { try std.Io.Dir.cwd().createDirPath(ctx.iozz, dirz); held = try lock.take(ctx.allo, ctx.iozz, dirz); }
var store: ?sent.Sent = if (ctx.args.live) try sent.Sent.open(ctx.allo, dbzz, ctx.conf.busy_msec) else if (ctxz.have(ctx, dbzz)) try sent.Sent.read(dbzz, ctx.conf.busy_msec) else null; defer if (store) |*one| one.close();
if (store) |*one| { if (!ctx.args.again) { if (try one.done(&id, CF.grou, CF.item, 0) and !try one.pending(&id)) out.state = "done" else if (try one.pending(&id)) return error.Unsure; } }
if (ctx.args.live and std.mem.eql(u8, out.state, "send")) { out.article_id = try publish(ctx, part, &store.?, &id, arti.json); out.state = "posted"; }
if (ctx.args.json) try ctxz.json(ctx, out) else try ctxz.outz(ctx, "{s}  \"{s}\" · {d} paragraphs · {d} images{s}{s}{s}", .{ out.state, out.title, out.paragraphs, out.images, if (out.article_id.len > 0) " · article " else "", out.article_id, if (out.dry_run) " · nothing sent (add --live)" else "" }); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
