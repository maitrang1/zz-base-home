// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: scor command: score every creator again against one brief or all briefs
// Flo: lock (live) > open db > begin > prepare briefs > pass over creators > commit (live) or roll back (dry) > print counts
// I/O: Ctxz (caller) > summary on stdout; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const pass = @import("ru-scor-pass.zig");
const Sout = struct { briefs: usize, creators: u64, scored: u64, created: u64, changed: u64, same: u64, flips: u64 };
pub fn runzScor(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; var lckz = try ctx3.lockTake(ctx2); defer if (lckz) |*lk| lk.release(); var dbzz = try ctx3.dbOpen(ctx2, if (args.live) .live else .dry); defer dbzz.close(); const named = try pass.prepAll(allo, &dbzz, args.brie); if (named.len == 0) return error.NoBrie; try dbzz.begi(); errdefer dbzz.roll(); const pcn = try pass.passAll(ctx2.init.gpa, &dbzz, ctx2.conf, named, ctx3.nowzMill(ctx2)); try ctx3.txnEnd(ctx2, &dbzz);
const outc: Sout = .{ .briefs = named.len, .creators = pcn.rows, .scored = pcn.scored, .created = pcn.created, .changed = pcn.changed, .same = pcn.same, .flips = pcn.flips }; const plai = try std.fmt.allocPrint(allo, "scor | briefs {d} | creators {d} | scores {d} (new {d} changed {d} same {d}) | status flips {d} | {s}", .{ outc.briefs, outc.creators, outc.scored, outc.created, outc.changed, outc.same, outc.flips, ctx3.modeWord(ctx2) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
