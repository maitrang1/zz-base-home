// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: mark: record that a send already happened, for the next chek to see
// Flo: contact + channel valid > dry-run shows the row that would be appended > --live: lock, re-check ledger size, append one row. Never re-runs the hours/cap check: chek alone decides.
// I/O: Ctxz (caller) > stdout document, exit 0; one row appended on --live
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const core = @import("ru-hour-core.zig"); const file = @import("st-hour-file.zig"); const lock = @import("ru-lock-main.zig");
const Docz = struct { act: []const u8, cont: []const u8, chan: []const u8, seq: u64, saved: bool };
pub fn runzMark(ctx2: *ctx3.Ctxz) !u8 { const cont = try ctx3.contGet(ctx2); const chan = try ctx3.chanGet(ctx2);
if (!ctx2.args.live) { const docz: Docz = .{ .act = "dryrun", .cont = cont, .chan = chan.chan_name, .seq = 0, .saved = false }; const plai = try std.fmt.allocPrint(ctx2.allo, "dryrun: would mark {s} on {s}", .{ cont, chan.chan_name }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, plai)); return 0; }
var lokz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lokz.release(); const rows = try ctx3.rowsGet(ctx2); const nowz = ctx3.nowzMill(ctx2); const seq: u64 = rows.len + 1; const row: core.Row = .{ .seq = seq, .ts_ms = nowz, .run = ctx2.runz, .cont = cont, .chan = chan.chan_name }; try file.ledgAppend(ctx2.allo, ctx2.iozz, ctx2.dirz, try core.rowzMake(ctx2.allo, row));
const docz: Docz = .{ .act = "mark", .cont = cont, .chan = chan.chan_name, .seq = seq, .saved = true }; const plai = try std.fmt.allocPrint(ctx2.allo, "mark: {s} on {s} seq {d}", .{ cont, chan.chan_name, seq }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
