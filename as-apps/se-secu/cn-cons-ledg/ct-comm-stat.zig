// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat and chan commands: read-only, no writes, no network
// Flo: stat prints version, counts, ledger size, data path > chan lists channels and purposes
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cons = @import("ru-cons-ledg.zig"); const file = @import("st-cons-file.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, chan_coun: usize, purp_coun: usize, expi_dayz: u32, ledg_rows: i64, ledg_byte: usize, data_path: []const u8 };
const Chpu = struct { chan_list: []const []const u8, purp_list: []const []const u8 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { const conf = ctx2.conf; var rows: i64 = -1; var bytz: usize = 0; if (file.ledgRead(ctx2.allo, ctx2.iozz, ctx2.dirz, conf.ledg_byte_maxz)) |byte| { bytz = byte.len; if (cons.countRows(ctx2.allo, byte)) |coun| { rows = @intCast(coun); } else |_| {} } else |_| {} const stat: Stat = .{ .appz = "cn-cons-ledg", .vers = ctx3.VERS, .mode = "read-only", .chan_coun = conf.chan_list.len, .purp_coun = conf.purp_list.len, .expi_dayz = conf.expi_dayz, .ledg_rows = rows, .ledg_byte = bytz, .data_path = ctx2.dirz }; const plai = try std.fmt.allocPrint(ctx2.allo, "cn-cons-ledg {s} | {s} | channels {d} | purposes {d} | ledger rows {d} (-1 = unreadable) | data {s}", .{ stat.vers, stat.mode, stat.chan_coun, stat.purp_coun, stat.ledg_rows, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
pub fn runzChan(ctx2: *ctx3.Ctxz) !u8 { const allo = ctx2.allo; const chnz = try std.mem.join(allo, ",", ctx2.conf.chan_list); const purz = try std.mem.join(allo, ",", ctx2.conf.purp_list); const plai = try std.fmt.allocPrint(allo, "channels: {s}\npurposes: {s}\nexpiry days: {d} (0 = never)", .{ chnz, purz, ctx2.conf.expi_dayz }); const docz: Chpu = .{ .chan_list = ctx2.conf.chan_list, .purp_list = ctx2.conf.purp_list }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
