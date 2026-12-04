// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Turn table cells into Sheets RAW value batches under a byte cap
// Flo: row > JSON array (text quoted, number bare, flag true/false, empty ""; short rows padded with "" to the table width so old cells are cleared) > add rows to the batch until the cap > next batch starts at the next row
// I/O: Tabl + byte cap (caller) > list of Bat (first row number, JSON array of rows)
// ===================================================================
const std = @import("std"); const pars = @import("ru-tabl-pars.zig");
pub const Bat = struct { row1: usize, json: []const u8, rows: usize };
pub fn rowJson(allo: std.mem.Allocator, row: []const pars.Cell, cols: usize) ![]u8 { var out: std.Io.Writer.Allocating = .init(allo); const wrt = &out.writer; try wrt.writeByte('['); for (row, 0..) |cel, idx| { if (idx > 0) try wrt.writeByte(','); switch (cel) { .text => |txt| try std.json.Stringify.value(txt, .{}, wrt), .numb => |num| try wrt.writeAll(num), .flag => |flg| try wrt.writeAll(if (flg) "true" else "false"), .empt => try wrt.writeAll("\"\"") } } var pad = row.len; while (pad < cols) : (pad += 1) try wrt.writeAll(if (pad > 0) ",\"\"" else "\"\""); try wrt.writeByte(']'); return out.toOwnedSlice(); }
pub fn batches(allo: std.mem.Allocator, tabl: pars.Tabl, maxb: usize) ![]const Bat { var out: std.ArrayList(Bat) = .empty; var cur: std.ArrayList(u8) = .empty; var row1: usize = 1; var cnt: usize = 0; for (tabl.rows, 0..) |row, idx| { const one = try rowJson(allo, row, tabl.cols); if (cnt > 0 and cur.items.len + one.len + 2 > maxb) { try cur.append(allo, ']'); try out.append(allo, .{ .row1 = row1, .json = try cur.toOwnedSlice(allo), .rows = cnt }); row1 = idx + 1; cnt = 0; } try cur.append(allo, if (cnt == 0) '[' else ','); try cur.appendSlice(allo, one); cnt += 1; } if (cnt > 0) { try cur.append(allo, ']'); try out.append(allo, .{ .row1 = row1, .json = try cur.toOwnedSlice(allo), .rows = cnt }); } return out.toOwnedSlice(allo); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
