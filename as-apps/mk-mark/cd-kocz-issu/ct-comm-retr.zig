// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: retr command: retire one code (it stays in the list, new usage stops after the grace days)
// Flo: check flags > lock (live) > open db > begin > retire > commit (live) or roll back (dry) > print result
// I/O: Ctxz (caller) > one line or JSON, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const oper = @import("ru-code-oper.zig"); const vali = @import("ru-code-vali.zig");
pub fn runzRetr(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; if (args.sele.len == 0) return erro.usag("retr needs", "a code or an id"); const note = try vali.textCano(allo, args.note, ctx2.conf.text_byte_maxz); const nowz = ctx3.nowzMill(ctx2);
var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); const cod = try oper.pickCode(&dbzz, allo, args.sele); const outc = try oper.retireOne(allo, &dbzz, cod.keyz, note, nowz); try ctx3.txnEnd(ctx2, &dbzz);
const plai = try std.fmt.allocPrint(allo, "retr | #{d} {s} | {s} | event {s} | {s}", .{ outc.keyz, outc.codz, if (outc.same) "already retired" else "act > ret", if (outc.event) "written" else "none", ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
