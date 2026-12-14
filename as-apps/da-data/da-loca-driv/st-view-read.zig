// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the listed columns of one view (or table) into NDJSON bytes
// Flo: open read-only > SELECT the listed columns only (ORDER BY sort if set) > one JSON object per row > stop at the caps
// I/O: database path + view spec + caps (caller) > Res (NDJSON bytes, row count); TooBig, BadText or an SQLite error; the database is never written
// ===================================================================
const std = @import("std"); const sqli = @import("st-indx-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .busy = 5000, .intz = 1, .real = 2, .text = 3 };
pub const Res = struct { ndj: []const u8, rows: u64 };
fn ident(allo: std.mem.Allocator, out: *std.ArrayList(u8), name: []const u8) !void { try out.append(allo, '"'); for (name) |chr| { if (chr == '"') try out.append(allo, '"'); try out.append(allo, chr); } try out.append(allo, '"'); }
pub fn sqlOf(allo: std.mem.Allocator, view: cfgz.Viewz) ![:0]const u8 { var out: std.ArrayList(u8) = .empty; try out.appendSlice(allo, "SELECT "); for (view.cols, 0..) |col, idx| { if (idx > 0) try out.append(allo, ','); try ident(allo, &out, col); } try out.appendSlice(allo, " FROM "); try ident(allo, &out, view.view); if (view.sort.len > 0) { try out.appendSlice(allo, " ORDER BY "); try ident(allo, &out, view.sort); } try out.append(allo, ';'); return allo.dupeSentinel(u8, out.items, 0); }
fn cell(allo: std.mem.Allocator, out: *std.ArrayList(u8), stm: *sqli.Stmt, idx: c_int) !void { const typ = stm.colzType(idx); if (typ == CF.intz or typ == CF.real) { const num = stm.colzText(idx); try out.appendSlice(allo, if (std.mem.indexOf(u8, num, "Inf") != null) "null" else num); return; } if (typ != CF.text) return out.appendSlice(allo, "null"); const text = stm.colzText(idx); if (!std.unicode.utf8ValidateSlice(text)) return error.BadText; try out.appendSlice(allo, try std.json.Stringify.valueAlloc(allo, text, .{})); }
pub fn read(allo: std.mem.Allocator, path: [:0]const u8, view: cfgz.Viewz, byte_maxx: u64, cell_maxx: u64) !Res { var dbzz = try sqli.Dbzz.open(path, true, CF.busy, ""); defer dbzz.close(); var stm = dbzz.prep(try sqlOf(allo, view)) catch |err| { logz.logz("view", .warn, "query refused", dbzz.errz(), "check view, cols and sort in view_list"); return err; }; defer stm.fini(); var keys: std.ArrayList([]const u8) = .empty; for (view.cols) |col| try keys.append(allo, try std.json.Stringify.valueAlloc(allo, col, .{})); var out: std.ArrayList(u8) = .empty; var rows: u64 = 0;
while (try stm.step()) { rows += 1; if ((rows + 1) * view.cols.len > cell_maxx) return error.TooBig; for (keys.items, 0..) |key, idx| { try out.append(allo, if (idx == 0) '{' else ','); try out.appendSlice(allo, key); try out.append(allo, ':'); try cell(allo, &out, &stm, @intCast(idx)); } try out.appendSlice(allo, "}\n"); if (out.items.len > byte_maxx) return error.TooBig; }
return .{ .ndj = out.items, .rows = rows }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
