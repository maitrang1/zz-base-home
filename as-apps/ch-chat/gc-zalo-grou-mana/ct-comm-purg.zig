// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: purg command: blank the names of members who are out (wish and fact) and the text of finished posts older than N days (rows stay)
// Flo: days from --days or keep_days_dflt > cutoff = now - days > dry-run counts > live: lock > one transaction: blank them > print
// I/O: Ctxz with [--days --live] (caller) > stdout line or JSON, exit 0 / 2 bad days / 4 lock
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const mbst = @import("st-grou-memb.zig"); const psst = @import("st-grou-post.zig"); const lock = @import("ru-lock-main.zig");
const DAYZ: i64 = 86400000;
const Outp = struct { days: u32, cutoff_ms: i64, members: i64, posts: i64, mode: []const u8 };
pub fn runzPurg(ctx2: *ctx3.Ctxz) !u8 { const days = ctx2.args.days orelse ctx2.conf.keep_days_dflt; if (days < 1 or days > 3650) return error.BadDays; const cutz = (try ctx3.nowzMill(ctx2)) - @as(i64, days) * DAYZ; var memb: i64 = 0; var post: i64 = 0;
if (ctx3.dbHave(ctx2)) { if (ctx2.args.live) { var lokz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lokz.release(); var dbzz = try ctx3.dbOpen(ctx2, .live); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); memb = try mbst.purgRun(&dbzz, cutz); post = try psst.purgRun(&dbzz, cutz); try dbzz.comm(); } else { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); memb = try mbst.purgCount(&dbzz, cutz); post = try psst.purgCount(&dbzz, cutz); } }
const outp: Outp = .{ .days = days, .cutoff_ms = cutz, .members = memb, .posts = post, .mode = if (ctx2.args.live) "purged" else "dry-run" }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, try std.fmt.allocPrint(ctx2.allo, "purg | older than {d} days (before {s}) | members {d} | posts {d} | {s}", .{ days, try ctx3.isoz(ctx2.allo, cutz), memb, post, outp.mode }))); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
