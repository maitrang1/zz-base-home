// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: prof: hand a post to the phone for the profile diary
// Flo: inputs > claim check > send text and media to own cloud chat > owner shares it from the phone
// I/O: Ctx > za-zalo-webs calls, prof log, report on stdout, exit 0 1 3 4
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const grou = @import("ct-comm-grou.zig");
const CF = .{ .dbnm = "st-prof-rawz.db", .note = "Zalo Web cannot post to the diary: on the phone, open your cloud chat and share it to Nhật ký" };
pub fn runz(ctx: *const ctxz.Ctx) !u8 {
if (ctx.args.part.len == 0) return error.BadUsage; const part = cfgz.partOf(ctx.conf, ctx.args.part) orelse return error.NoPart; const post = try grou.postOf(ctx, part.part_iden); try grou.claims(ctx, post.texts);
// own chat: no posting hours, gaps or caps apply
var own = ctx.*; own.conf.hour_open = 0; own.conf.hour_shut = 24; own.conf.post_gapz_mins = 0; own.conf.grou_cap_dayz = std.math.maxInt(u32); own.conf.post_cap_dayz = std.math.maxInt(u32);
const code = try grou.go(&own, "prof", part, post, &.{.{ .name = part.self_chat }}, CF.dbnm); if (!ctx.args.json) try ctxz.outz(ctx, "{s}", .{CF.note}); return code; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
