// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: appr, rjct and deny commands: the owner decides one request
// Flo: one transaction; dry-run rolls back
// I/O: args + db (caller) > text or JSON
// Run: zig build test -Dfile=ct-comm-deci.zig
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const oper = @import("ru-ugcc-oper.zig");
fn runTo(ctx2: *ctx3.Ctxz, comptime to: oper.To) !u8 { const args = ctx2.args; const allo = ctx2.allo; const name = @tagName(to); if (args.sele.len == 0) return erro.usag(name ++ " needs", "a request code or an id"); const nowz = ctx3.nowzMill(ctx2);
var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); try dbzz.begi(); errdefer dbzz.roll(); const req = try oper.pickReq(&dbzz, allo, args.sele); const outc = try oper.decideOne(allo, &dbzz, req.keyz, to, nowz); try ctx3.txnEnd(ctx2, &dbzz);
const plai = try std.fmt.allocPrint(allo, "{s} | #{d} {s} | {s} | event {s} | {s}", .{ name, outc.keyz, outc.rcod, if (outc.same) "already so" else "done", if (outc.event) "written" else "none", ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
pub fn runzAppr(ctx2: *ctx3.Ctxz) !u8 { return runTo(ctx2, .appr); }
pub fn runzRjct(ctx2: *ctx3.Ctxz) !u8 { return runTo(ctx2, .rjct); }
pub fn runzDeny(ctx2: *ctx3.Ctxz) !u8 { return runTo(ctx2, .deny); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
