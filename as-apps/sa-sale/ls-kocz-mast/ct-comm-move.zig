// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: move command: set a creator's status by hand (bloc is final)
// Flo: check flags > lock (live) > open db > begin > moveOne > commit (live) or roll back (dry) > print result
// I/O: Ctxz (caller) > one line or JSON, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const oper = @import("ru-kocz-oper.zig"); const vali = @import("ru-kocz-vali.zig");
pub fn runzMove(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; if (args.sele.len == 0) return erro.usag("move needs", "a creator id or plat:hand"); if (args.to.len == 0) return erro.usag("move needs", "--to pros|shor|cont|nego|actv|paus|done|drop|bloc"); const to = try vali.statCano(args.to); const note = try vali.textCano(allo, args.note, ctx2.conf.text_byte_maxz); const nowz = ctx3.nowzMill(ctx2);
var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); const koc = try oper.pickKocz(&dbzz, allo, ctx2.conf, args.sele); const outc = try oper.moveOne(allo, &dbzz, koc.keyz, to, note, nowz); try ctx3.txnEnd(ctx2, &dbzz);
const plai = try std.fmt.allocPrint(allo, "move | #{d} {s}:{s} | {s} > {s}{s} | event {s} | {s}", .{ outc.keyz, outc.plat, outc.hand, outc.frmz, outc.to, if (outc.same) " (no change)" else "", if (outc.event) "written" else "none", ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
