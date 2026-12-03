// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: move command: change the status of one order along the path
// Flo: check flags and words > lock (live) > open db > begin > moveOne > commit (live) or roll back (dry) > print result
// I/O: Ctxz (caller) > stdout; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const move = @import("ru-ordr-move.zig"); const vali = @import("ru-ordr-vali.zig");
pub fn runzMove(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; if (args.sele.len == 0) return erro.usag("move needs", "an order id or ref"); if (args.to.len == 0) return erro.usag("move needs", "--to new|pack|ship|dlvd|canc|retn|lost"); const to = try vali.statCano(args.to); const carr = try vali.carrCano(ctx2.conf, args.carr); const trak = try vali.trakCano(allo, args.trak); const note = try vali.textCano(allo, args.note, ctx2.conf.text_byte_maxz); const nowz = ctx3.nowzMill(ctx2); const whenz = try vali.seenCano(args.time, nowz);
var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); const ord = try move.pickOrdr(&dbzz, allo, args.sele); const outc = try move.moveOne(allo, &dbzz, ord.keyz, to, carr, trak, note, whenz, nowz); try ctx3.txnEnd(ctx2, &dbzz);
const plai = try std.fmt.allocPrint(allo, "move | #{d} {s} | {s} > {s}{s} | event {s} | {s}", .{ outc.keyz, outc.refz, outc.from, outc.to, if (outc.same) " (no change)" else "", if (outc.event) "written" else "none", ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
