// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Receive ledger core: one row per accepted delivery, strict parse, dedupe lookup, paging
// Flo: rowzMake writes a row > rowOf parses one strictly > rowsAll checks seq = line number > dupeOf finds src + id > pageOf returns rows after a seq
// I/O: ledger bytes (caller) > Row list (arena owned); a damaged row gives LedgerBad
// ===================================================================
const std = @import("std");
pub const Row = struct { seq: u64, ts_ms: i64, run: []const u8, src: []const u8, id: []const u8, evnt: []const u8, hash: []const u8, size: u64, file: []const u8, st: []const u8 };
pub fn rowzMake(allo: std.mem.Allocator, row: Row) ![]const u8 { const jsnz = try std.json.Stringify.valueAlloc(allo, row, .{}); return std.fmt.allocPrint(allo, "{s}\n", .{jsnz}); }
pub fn rowOf(allo: std.mem.Allocator, line: []const u8) !Row { const row = std.json.parseFromSliceLeaky(Row, allo, line, .{ .allocate = .alloc_always }) catch return error.LedgerBad; if (!std.mem.eql(u8, row.st, "ack") or row.seq == 0) return error.LedgerBad; return row; }
pub fn rowsAll(allo: std.mem.Allocator, byte: []const u8) ![]const Row { var outz: std.ArrayList(Row) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); while (iter.next()) |raw| { const line = std.mem.trim(u8, raw, " \t\r"); if (line.len == 0) continue; const row = try rowOf(allo, line); if (row.seq != outz.items.len + 1) return error.LedgerBad; try outz.append(allo, row); } return outz.items; }
pub fn dupeOf(rows: []const Row, src: []const u8, id: []const u8) ?Row { for (rows) |row| { if (std.mem.eql(u8, row.src, src) and std.mem.eql(u8, row.id, id)) return row; } return null; }
pub fn nextSeq(rows: []const Row) u64 { return rows.len + 1; }
pub fn countOf(rows: []const Row, src: []const u8) usize { var coun: usize = 0; for (rows) |row| { if (std.mem.eql(u8, row.src, src)) coun += 1; } return coun; }
pub fn pageOf(allo: std.mem.Allocator, rows: []const Row, after: u64, src: []const u8, limz: usize) ![]const Row { var outz: std.ArrayList(Row) = .empty; for (rows) |row| { if (row.seq <= after) continue; if (src.len > 0 and !std.mem.eql(u8, row.src, src)) continue; if (outz.items.len >= limz) break; try outz.append(allo, row); } return outz.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
