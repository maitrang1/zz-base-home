// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: mess: one message to one person; a stranger needs a phone number and an opt-in on record
// Flo: check --to > build the post > opt-in check (stranger) > claims > the shared send path, own log and daily cap
// I/O: Ctx > consent checker and za-zalo-webs calls, sent log, report on stdout, exit 0 1 3 4
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const grou = @import("ct-comm-grou.zig"); const tool = @import("ru-post-runz.zig");
const CF = .{ .dbnm = "st-mess-sent.db", .maxz = 100, .dmin = 9, .dmax = 15, .pers = "#person", .note = "if it says blocked: Zalo is not signed in, or this person is not a contact (--stranger needs an opt-in)" };
// a stranger is reached by phone number only, because the sender matches names loosely; "#" would override the person mark
pub fn toOk(to: []const u8, stran: bool) bool { if (to.len == 0 or to.len > CF.maxz or to[0] == '-' or !std.unicode.utf8ValidateSlice(to)) return false; for (to) |chr| { if (chr < 32 or chr == 127 or chr == '#') return false; } if (!stran) return true; if (to.len < CF.dmin or to.len > CF.dmax) return false; for (to) |chr| { if (!std.ascii.isDigit(chr)) return false; } return true; }
// no checker, no stranger: this one never switches off
fn optIn(ctx: *const ctxz.Ctx, to: []const u8) !void { if (ctx.conf.cons_exec.len == 0) return error.NoOptIn; const argv = try tool.argvOf(ctx.allo, ctx.conf.cons_exec, ctx.conf.cons_argz, &.{}, .{ .name = to }); const code = tool.exitOf(ctx.allo, ctx.iozz, ctx.conf.runz_secs_maxz, argv); if (code == 3) return error.NoOptIn; if (code != 0) return error.ConsFail; }
pub fn runz(ctx: *const ctxz.Ctx) !u8 {
if (ctx.args.part.len == 0 or !toOk(ctx.args.to, ctx.args.stran)) return error.BadUsage; const part = cfgz.partOf(ctx.conf, ctx.args.part) orelse return error.NoPart; var post = try grou.postOf(ctx, part.part_iden);
if (ctx.args.stran) { try optIn(ctx, ctx.args.to); post.more = ctx.conf.forc_argz; } else post.sufx = CF.pers;
try grou.claims(ctx, post.texts);
var own = ctx.*; own.conf.post_gapz_mins = 0; own.conf.grou_cap_dayz = ctx.conf.mess_cap_dayz; own.conf.post_cap_dayz = ctx.conf.mess_cap_dayz;
const code = try grou.go(&own, "mess", part, post, &.{.{ .name = ctx.args.to }}, CF.dbnm); if (code == 4 and !ctx.args.json and !ctx.args.stran) try ctxz.outz(ctx, "{s}", .{CF.note}); return code; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
