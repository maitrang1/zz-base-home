// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: purg command: blank the customer text, context and draft of sent or dropped items older than N days (rows stay)
// Flo: days from --days or keep_days_dflt > cutoff = now - days > dry-run counts > live: lock > one transaction: blank them > print
// I/O: Ctxz with [--days --live] (caller) > stdout line or JSON, exit 0 / 2 bad days / 4 lock
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const itst = @import("st-repl-item.zig"); const lock = @import("ru-lock-main.zig");
const DAYZ: i64 = 86400000;
const Outp = struct { days: u32, cutoff_ms: i64, items: i64, mode: []const u8 };
pub fn runzPurg(ctx2: *ctx3.Ctxz) !u8 { const days = ctx2.args.days orelse ctx2.conf.keep_days_dflt; if (days < 1 or days > 3650) return error.BadDays; const cutz = (try ctx3.nowzMill(ctx2)) - @as(i64, days) * DAYZ; var cnt: i64 = 0;
if (ctx3.dbHave(ctx2)) { if (ctx2.args.live) { var lokz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lokz.release(); var dbzz = try ctx3.dbOpen(ctx2, .live); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); cnt = try itst.purgRun(&dbzz, cutz); try dbzz.comm(); } else { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); cnt = try itst.purgCount(&dbzz, cutz); } }
const outp: Outp = .{ .days = days, .cutoff_ms = cutz, .items = cnt, .mode = if (ctx2.args.live) "purged" else "dry-run" }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, try std.fmt.allocPrint(ctx2.allo, "purg | older than {d} days (before {d}) | items {d} | {s}", .{ days, cutz, cnt, outp.mode }))); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
