// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: photos: list rows in upload order, day state, problems
// Flo: load photos file + check every photo > pick the day (--day or today local) > one line per row: due or wait > problems last > exit 3 if any
// I/O: Ctxz (caller) > stdout text or one JSON object; exit 0 or 3
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const phoz = @import("ru-phot-load.zig"); const datz = @import("ut-date-calc.zig");
const Row = struct { keyz: []const u8, cate: []const u8, file: []const u8, rank: u32, star: []const u8, when: []const u8 };
const Pro3 = struct { row: usize, idzz: []const u8, mesg: []const u8 };
const Outp = struct { day: []const u8, photos: []const Row, problems: []const Pro3 };
pub fn dayOf(ctx2: *const ctx3.Ctxz) !datz.Dayz { if (ctx2.args.day.len > 0) return datz.parse(ctx2.args.day); return datz.locaOf(ctx3.nowzMill(ctx2), ctx2.conf.zone_offs_mins).dayz; }
pub fn loadOrBad(ctx2: *const ctx3.Ctxz) !phoz.Load { const path = try ctx3.photPath(ctx2); return (try phoz.load(ctx2.allo, ctx2.iozz, ctx2.conf, ctx2.dirz, path)) orelse { logz.logz("phot", .erro, "photos file not found", path, "create it as shown in HOW-TO"); return error.BadPhot; }; }
pub fn goodList(ctx2: *const ctx3.Ctxz, lodz: phoz.Load) ![]phoz.Phot { var outp: std.ArrayList(phoz.Phot) = .empty; for (lodz.list, 0..) |phot, indx| { if (!phoz.isBad(lodz, indx)) try outp.append(ctx2.allo, phot); } return phoz.order(ctx2.allo, outp.items); }
pub fn runzPhot(ctx2: *ctx3.Ctxz) !u8 { const lodz = try loadOrBad(ctx2); const dayz = try dayOf(ctx2); var dbuf: [10]u8 = undefined; const dayt = try ctx2.allo.dupe(u8, datz.fmtz(&dbuf, dayz)); var rows: std.ArrayList(Row) = .empty; var probs: std.ArrayList(Pro3) = .empty; var plai: std.ArrayList(u8) = .empty; for (try goodList(ctx2, lodz)) |phot| { const row: Row = .{ .keyz = try phoz.keyzOf(ctx2.allo, phot), .cate = phot.cate, .file = phot.file, .rank = phot.rank, .star = phot.star, .when = if (phoz.dueOn(phot, dayz)) "due" else "wait" }; try rows.append(ctx2.allo, row); try plai.print(ctx2.allo, "{s} | {s} | rank {d} | {s} | from {s} | {s}\n", .{ row.keyz, row.cate, row.rank, row.file, if (row.star.len == 0) "-" else row.star, row.when }); }
for (lodz.probs) |prob| { try probs.append(ctx2.allo, .{ .row = prob.indx, .idzz = prob.idzz, .mesg = prob.mesg }); try plai.print(ctx2.allo, "bad | row {d} | {s} | {s}\n", .{ prob.indx, prob.idzz, prob.mesg }); } try plai.print(ctx2.allo, "photos {d} | ok {d} | bad {d} | day {s}", .{ lodz.list.len, rows.items.len, probs.items.len, dayt }); const outp: Outp = .{ .day = dayt, .photos = rows.items, .problems = probs.items }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, plai.items)); return if (probs.items.len > 0) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
