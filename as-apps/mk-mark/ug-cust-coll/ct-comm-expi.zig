// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: expi command: revoke every consent whose end time has passed
// Flo: one transaction; dry-run rolls back
// I/O: args + db (caller) > text or JSON
// Run: zig build test -Dfile=ct-comm-expi.zig
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const oper = @import("ru-ugcc-oper.zig"); const vali = @import("ru-ugcc-vali.zig"); const erro = @import("er-erro-type.zig");
pub fn runzExpi(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; const nowz = ctx3.nowzMill(ctx2); const atz = if (args.sele.len > 0) (vali.seenCano(args.sele, nowz + @as(i64, ctx2.conf.expr_days_maxz) * 86400000) catch return erro.usag("expi time must be an ISO UTC time or epoch, got", args.sele)) else nowz;
var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); const outc = try oper.expiAll(allo, &dbzz, atz, nowz); try ctx3.txnEnd(ctx2, &dbzz);
const plai = try std.fmt.allocPrint(allo, "expi | at {d} | expired {d} | events {d} | {s}", .{ atz, outc.expired, outc.events, ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
