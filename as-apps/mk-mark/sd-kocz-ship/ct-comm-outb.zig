// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: outb command: write pending sample events (ship, dlvd, canc, retn, lost) to one outbox file for ls-kocz-mast
// Flo: lock (live) > open db > write pending events (capped) > mark sent (live) or only report (dry) > print result
// I/O: Ctxz (caller) > outbox ndj file (live) + stdout; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const outb = @import("ru-outb-writ.zig");
pub fn runzOutb(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; if (args.sele.len > 0) return erro.usag("outb takes no word, got", args.sele); var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); const outc = try outb.outbRun(allo, ctx2.iozz, ctx2.conf, &dbzz, ctx2.dirz, args.live, ctx3.nowzMill(ctx2));
const plai = if (outc.events == 0) try std.fmt.allocPrint(allo, "outb | nothing to send | {s}", .{ctx3.modeWord(ctx2)}) else try std.fmt.allocPrint(allo, "outb | events {d} | seq {d}-{d} | remaining {d} | {s} | {s}", .{ outc.events, outc.first_seq, outc.last_seq, outc.remaining, outc.file, ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
