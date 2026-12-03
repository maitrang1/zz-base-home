// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: hours: check the hours file, show what it manages
// Flo: load hours file > one line per location: week, special days, attributes > problems last > exit 3 if any
// I/O: Ctxz (caller) > stdout text or one JSON object; exit 0 or 3
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const hol = @import("ru-hour-load.zig"); const datz = @import("ut-date-calc.zig");
const Row = struct { loca: []const u8, week: bool, open_dayz: u32, spec_rows: usize, spec_upco: usize, attr_rows: usize };
const Pro3 = struct { row: usize, loca: []const u8, mesg: []const u8 };
const Outp = struct { day: []const u8, locations: []const Row, problems: []const Pro3 };
pub fn loadOrBad(ctx2: *const ctx3.Ctxz) !hol.Load { const path = try ctx3.hourPath(ctx2); return (try hol.load(ctx2.allo, ctx2.iozz, ctx2.conf, path, ctx3.todayOf(ctx2))) orelse { logz.logz("hour", .erro, "hours file not found", path, "create it as shown in HOW-TO"); return error.BadHour; }; }
pub fn runzHour(ctx2: *ctx3.Ctxz) !u8 { const lodz = try loadOrBad(ctx2); const today = ctx3.todayOf(ctx2); var dbuf: [10]u8 = undefined; const dayt = try ctx2.allo.dupe(u8, datz.fmtz(&dbuf, today)); var rows: std.ArrayList(Row) = .empty; var probs: std.ArrayList(Pro3) = .empty; var plai: std.ArrayList(u8) = .empty;
for (lodz.list) |wish| { var opdz: u32 = 0; if (wish.week) |week| { for (week) |slots| { if (slots.len > 0) opdz += 1; } } var upco: usize = 0; if (wish.spec) |specs| { for (specs) |spec| { if (datz.numOf(spec.endz) >= datz.numOf(today)) upco += 1; } } const row: Row = .{ .loca = wish.loca, .week = wish.week != null, .open_dayz = opdz, .spec_rows = if (wish.spec) |specs| specs.len else 0, .spec_upco = upco, .attr_rows = wish.attr.len }; try rows.append(ctx2.allo, row); try plai.print(ctx2.allo, "{s} | week {s} (open {d} of 7 days) | special {d} (upcoming {d}) | attributes {d}\n", .{ row.loca, if (row.week) "managed" else "-", row.open_dayz, row.spec_rows, row.spec_upco, row.attr_rows }); }
for (lodz.probs) |prob| { try probs.append(ctx2.allo, .{ .row = prob.indx, .loca = prob.loca, .mesg = prob.mesg }); try plai.print(ctx2.allo, "bad | row {d} | {s} | {s}\n", .{ prob.indx, prob.loca, prob.mesg }); } try plai.print(ctx2.allo, "locations {d} | ok {d} | bad {d} | day {s}", .{ lodz.list.len + lodz.probs.len, rows.items.len, probs.items.len, dayt }); const outp: Outp = .{ .day = dayt, .locations = rows.items, .problems = probs.items }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, plai.items)); return if (probs.items.len > 0) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
