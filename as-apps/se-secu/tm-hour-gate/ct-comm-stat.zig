// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat, chan, hist, outb: read-only views
// Flo: stat counts rows and channels > chan lists windows and caps > hist lists one contact's marks (optional channel filter) > outb pages raw ledger rows after a seq
// I/O: Ctxz (caller) > stdout document, exit 0; nothing is written
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const core = @import("ru-hour-core.zig");
const CF = .{ .limz = 1000 };
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, chan_coun: usize, ledg_rows: i64, data_path: []const u8 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "tm-hour-gate", .vers = ctx3.VERS, .mode = "read-only", .chan_coun = ctx2.conf.chan_list.len, .ledg_rows = -1, .data_path = ctx2.dirz };
if (ctx3.rowsGet(ctx2)) |rows| { stat.ledg_rows = @intCast(rows.len); } else |_| {} // any read error (damaged, unreadable) shows as -1; stat never fails
const plai = try std.fmt.allocPrint(ctx2.allo, "tm-hour-gate {s} | {s} | channels {d} | ledger rows {d} (-1 = unreadable) | data {s}", .{ stat.vers, stat.mode, stat.chan_coun, stat.ledg_rows, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
pub fn runzChan(ctx2: *ctx3.Ctxz) !u8 { var lins: std.ArrayList(u8) = .empty; for (ctx2.conf.chan_list) |row| try lins.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{s} | hours {d}-{d} (tz {d} min) | cap {d} per {d} days\n", .{ row.chan_name, row.open_hour, row.close_hour, row.tzof_mins, row.cap_count, row.cap_dayz })); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, ctx2.conf.chan_list, std.mem.trimEnd(u8, lins.items, "\n"))); return 0; }
pub fn runzHist(ctx2: *ctx3.Ctxz) !u8 { const cont = try ctx3.contGet(ctx2); if (ctx2.args.chan != null) _ = try ctx3.chanGet(ctx2); const rows = try ctx3.rowsGet(ctx2); var outz: std.ArrayList(core.Row) = .empty; var lins: std.ArrayList(u8) = .empty; for (rows) |row| { if (!std.mem.eql(u8, row.cont, cont)) continue; if (ctx2.args.chan) |name| { if (!std.mem.eql(u8, row.chan, name)) continue; } try outz.append(ctx2.allo, row); try lins.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{d} {s} {s}\n", .{ row.ts_ms, row.cont, row.chan })); }
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outz.items, if (lins.items.len > 0) std.mem.trimEnd(u8, lins.items, "\n") else "no marks")); return 0; }
pub fn runzOutb(ctx2: *ctx3.Ctxz) !u8 { const rows = try ctx3.rowsGet(ctx2); const limz: usize = @min(ctx2.args.limz, CF.limz); var page: std.ArrayList(core.Row) = .empty; for (rows) |row| { if (row.seq <= ctx2.args.after) continue; if (page.items.len >= limz) break; try page.append(ctx2.allo, row); } if (ctx2.args.json) { try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, page.items, .{})); return 0; } for (page.items) |row| try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, row, .{})); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
