// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat and chan commands: read-only, no writes, no network
// Flo: stat prints version, counts, data path > chan lists every channel row
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, chan_coun: usize, lang_dflt: []const u8, text_byte_maxz: u32, data_path: []const u8 };
const Chrw = struct { chan_name: []const u8, kind_list: []const []const u8, limi_char: u32, posi_labl: []const u8, lang_dflt: []const u8 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { const stat: Stat = .{ .appz = "ai-labe-stam", .vers = ctx3.VERS, .mode = "read-only", .chan_coun = ctx2.conf.chan_list.len, .lang_dflt = ctx2.conf.lang_dflt, .text_byte_maxz = ctx2.conf.text_byte_maxz, .data_path = ctx2.dirz }; const plai = try std.fmt.allocPrint(ctx2.allo, "ai-labe-stam {s} | {s} | channels {d} | lang {s} | data {s}", .{ stat.vers, stat.mode, stat.chan_coun, stat.lang_dflt, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
pub fn runzChan(ctx2: *ctx3.Ctxz) !u8 { const allo = ctx2.allo; var rows: std.ArrayList(Chrw) = .empty; var lins: std.ArrayList(u8) = .empty; for (ctx2.conf.chan_list) |row| { const lang = row.lang_dflt orelse ctx2.conf.lang_dflt; try rows.append(allo, .{ .chan_name = row.chan_name, .kind_list = row.kind_list, .limi_char = row.limi_char, .posi_labl = row.posi_labl, .lang_dflt = lang }); const kinz = try std.mem.join(allo, ",", row.kind_list); try lins.appendSlice(allo, try std.fmt.allocPrint(allo, "{s} | {s} | limit {d} | {s} | {s}\n", .{ row.chan_name, kinz, row.limi_char, row.posi_labl, lang })); } const plai = std.mem.trimEnd(u8, lins.items, "\n"); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, rows.items, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
