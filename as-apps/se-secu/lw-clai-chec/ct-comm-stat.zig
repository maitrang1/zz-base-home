// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat, rulz, hist: read-only views
// Flo: stat counts rules and audit rows > rulz lists every banned word, severity, note and the safe-claim list > hist reads past audit rows after a seq
// I/O: Ctxz (caller) > stdout document, exit 0; nothing is written
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const audi = @import("st-clai-audi.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, banz_coun: usize, safz_coun: usize, audi_rows: i64, data_path: []const u8 };
fn rowsCoun(ctx2: *ctx3.Ctxz) i64 { const text = audi.readAll(ctx2.allo, ctx2.iozz, ctx2.dirz, ctx2.conf.audi_byte_maxz) catch return -1; var coun: i64 = 0; var iter = std.mem.splitScalar(u8, text, '\n'); while (iter.next()) |line| { if (line.len > 0) coun += 1; } return coun; }
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { const stat: Stat = .{ .appz = "lw-clai-chec", .vers = ctx3.VERS, .mode = "read-only", .banz_coun = ctx2.conf.banz_list.len, .safz_coun = ctx2.conf.safz_list.len, .audi_rows = rowsCoun(ctx2), .data_path = ctx2.dirz };
const plai = try std.fmt.allocPrint(ctx2.allo, "lw-clai-chec {s} | {s} | banned {d} | safe {d} | audit rows {d} (-1 = unreadable) | data {s}", .{ stat.vers, stat.mode, stat.banz_coun, stat.safz_coun, stat.audi_rows, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
pub fn runzRulz(ctx2: *ctx3.Ctxz) !u8 { var lins: std.ArrayList(u8) = .empty; try lins.appendSlice(ctx2.allo, "banned:"); for (ctx2.conf.banz_list) |rule| try lins.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "\n  {s} \"{s}\": {s}", .{ rule.sevz, rule.word, rule.note })); try lins.appendSlice(ctx2.allo, "\nsafe:"); for (ctx2.conf.safz_list) |safe| try lins.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "\n  \"{s}\"", .{safe})); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, .{ .banz = ctx2.conf.banz_list, .safz = ctx2.conf.safz_list }, lins.items)); return 0; }
pub fn runzHist(ctx2: *ctx3.Ctxz) !u8 { const text = try audi.readAll(ctx2.allo, ctx2.iozz, ctx2.dirz, ctx2.conf.audi_byte_maxz); var seqz: u64 = 0; var outz: std.ArrayList(std.json.Value) = .empty; var lins: std.ArrayList(u8) = .empty; var iter = std.mem.splitScalar(u8, text, '\n'); while (iter.next()) |line| { if (line.len == 0) continue; seqz += 1; if (seqz <= ctx2.args.after) continue; if (outz.items.len >= ctx2.args.limz) break; const valu = std.json.parseFromSliceLeaky(std.json.Value, ctx2.allo, line, .{}) catch continue; try outz.append(ctx2.allo, valu); try lins.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{d} {s}\n", .{ seqz, line })); }
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outz.items, if (lins.items.len > 0) std.mem.trimEnd(u8, lins.items, "\n") else "no rows")); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
