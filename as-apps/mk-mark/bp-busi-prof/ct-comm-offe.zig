// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: offers: list every offer row, its day state, and each problem
// Flo: load offers file > pick the day (--day or today local) > one line per row: due, wait or ended > problems last > exit 3 if any
// I/O: Ctxz (caller) > stdout text or one JSON object; exit 0 or 3
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const offz = @import("ru-offe-load.zig"); const datz = @import("ut-date-calc.zig");
const Row = struct { keyz: []const u8, kind: []const u8, star: []const u8, endz: []const u8, when: []const u8 };
const Pro3 = struct { row: usize, idzz: []const u8, mesg: []const u8 };
const Outp = struct { day: []const u8, offers: []const Row, problems: []const Pro3 };
pub fn dayOf(ctx2: *const ctx3.Ctxz) !datz.Dayz { if (ctx2.args.day.len > 0) return datz.parse(ctx2.args.day); return datz.locaOf(ctx3.nowzMill(ctx2), ctx2.conf.zone_offs_mins).dayz; }
pub fn whenOf(offe: offz.Offe, dayz: datz.Dayz) []const u8 { if (offz.dueOn(offe, dayz)) return "due"; const sdaz = datz.parse(offe.star) catch return "bad"; return if (datz.keyOf(dayz) < datz.keyOf(sdaz)) "wait" else "ended"; }
pub fn loadOrBad(ctx2: *const ctx3.Ctxz) !offz.Load { const path = try ctx3.offePath(ctx2); return (try offz.load(ctx2.allo, ctx2.iozz, ctx2.conf, path)) orelse { logz.logz("offe", .erro, "offers file not found", path, "create it as shown in HOW-TO"); return error.BadOffe; }; }
pub fn runzOffe(ctx2: *ctx3.Ctxz) !u8 { const lodz = try loadOrBad(ctx2); const dayz = try dayOf(ctx2); var dbuf: [10]u8 = undefined; const dayt = try ctx2.allo.dupe(u8, datz.fmtz(&dbuf, dayz)); var rows: std.ArrayList(Row) = .empty; var probs: std.ArrayList(Pro3) = .empty; var plai: std.ArrayList(u8) = .empty; for (lodz.list, 0..) |offe, indx| { var bads = false; for (lodz.probs) |prob| { if (prob.indx == indx) bads = true; } if (bads) continue; const row: Row = .{ .keyz = try offz.keyzOf(ctx2.allo, offe), .kind = offe.kind, .star = offe.star, .endz = offe.endz, .when = whenOf(offe, dayz) }; try rows.append(ctx2.allo, row); try plai.print(ctx2.allo, "{s} | {s} | {s}..{s} | {s}\n", .{ row.keyz, row.kind, if (row.star.len == 0) "-" else row.star, if (row.endz.len == 0) "-" else row.endz, row.when }); }
for (lodz.probs) |prob| { try probs.append(ctx2.allo, .{ .row = prob.indx, .idzz = prob.idzz, .mesg = prob.mesg }); try plai.print(ctx2.allo, "bad | row {d} | {s} | {s}\n", .{ prob.indx, prob.idzz, prob.mesg }); } try plai.print(ctx2.allo, "offers {d} | ok {d} | bad {d} | day {s}", .{ lodz.list.len, rows.items.len, probs.items.len, dayt }); const outp: Outp = .{ .day = dayt, .offers = rows.items, .problems = probs.items }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, plai.items)); return if (probs.items.len > 0) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
