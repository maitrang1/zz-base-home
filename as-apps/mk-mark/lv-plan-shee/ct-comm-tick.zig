// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: tick command: start the sesss whose time has come and stop the ones that ended
// Flo: time (given or now) > due sesss > state moves + start/stop events
// I/O: Ctxz (caller) > summary on stdout; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const oper = @import("ru-plan-oper.zig"); const vali = @import("ru-plan-vali.zig");
pub fn runzTick(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; const nowz = ctx3.nowzMill(ctx2); const atz = if (args.sele.len > 0) try vali.whenCano(ctx2.conf, args.sele, nowz) else nowz;
var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); const outc = try oper.tickAll(allo, &dbzz, ctx2.conf, atz, nowz); try ctx3.txnEnd(ctx2, &dbzz);
const plai = try std.fmt.allocPrint(allo, "tick | at {d} | reminded {d} started {d} pinned {d} stopped {d} missed {d} | events {d} | {s}", .{ atz, outc.reminded, outc.started, outc.pinned, outc.stopped, outc.missed, outc.events, ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
