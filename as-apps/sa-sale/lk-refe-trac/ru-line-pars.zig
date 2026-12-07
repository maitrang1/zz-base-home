// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Generic CSV and JSONL line reader for any all-text row struct
// Flo: Liner(Raw, need): header names to columns > one CSV or JSON line to Raw; unknown column or key refused
// I/O: line text + Raw type (comptime) > Raw of trimmed text slices
// ===================================================================
const std = @import("std");
pub const Fmtz = enum { csv, jsonl };
pub fn lineClea(line: []const u8) []const u8 { return std.mem.trimEnd(u8, line, "\r"); }
pub fn csvSplit(allo: std.mem.Allocator, line: []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; var indx: usize = 0; while (true) { if (indx < line.len and line[indx] == '"') { var fld: std.ArrayList(u8) = .empty; indx += 1; var shut = false; while (indx < line.len) { if (line[indx] == '"') { if (indx + 1 < line.len and line[indx + 1] == '"') { try fld.append(allo, '"'); indx += 2; continue; } indx += 1; shut = true; break; } try fld.append(allo, line[indx]); indx += 1; } if (!shut) return error.BadRowz; try outp.append(allo, fld.items); if (indx < line.len) { if (line[indx] != ',') return error.BadRowz; indx += 1; continue; } break; } const next = std.mem.indexOfScalarPos(u8, line, indx, ',') orelse line.len; try outp.append(allo, line[indx..next]); if (next >= line.len) break; indx = next + 1; } return outp.items; }
fn jsonText(allo: std.mem.Allocator, valu: std.json.Value) ![]const u8 { return switch (valu) { .null => "", .string => |text| text, .integer => |numb| try std.fmt.allocPrint(allo, "{d}", .{numb}), .float => |flot| blk: { if (!std.math.isFinite(flot) or flot < 0 or flot > 1e12) return error.BadRowz; break :blk try std.fmt.allocPrint(allo, "{d}", .{@as(i64, @intFromFloat(@floor(flot)))}); }, .number_string => |text| text, else => error.BadRowz }; }
pub fn fmtzFrom(text: []const u8, path: []const u8) !Fmtz { if (text.len > 0) { if (std.mem.eql(u8, text, "csv")) return .csv; if (std.mem.eql(u8, text, "jsonl")) return .jsonl; return error.BadUsage; } if (std.ascii.endsWithIgnoreCase(path, ".csv")) return .csv; if (std.ascii.endsWithIgnoreCase(path, ".jsonl") or std.ascii.endsWithIgnoreCase(path, ".ndjson")) return .jsonl; return error.BadUsage; }
pub fn Liner(comptime Raw: type, comptime need: []const []const u8) type { return struct {
const FN = @typeInfo(Raw).@"struct".field_names;
pub const Cols = struct { pos: [FN.len]?usize = @splat(null), cntz: usize = 0 };
fn setz(raw: *Raw, idxz: usize, text: []const u8) void { inline for (FN, 0..) |nmzz, indx| { if (indx == idxz) @field(raw, nmzz) = text; } }
fn fieldIdx(name: []const u8) ?usize { inline for (FN, 0..) |nmzz, indx| { if (std.ascii.eqlIgnoreCase(name, nmzz)) return indx; } return null; }
pub fn csvHead(allo: std.mem.Allocator, line: []const u8) !Cols { var text = lineClea(line); if (std.mem.startsWith(u8, text, "\xEF\xBB\xBF")) text = text[3..]; const flds = csvSplit(allo, text) catch return error.BadFile; var cols: Cols = .{ .cntz = flds.len }; for (flds, 0..) |fld, indx| { const idxz = fieldIdx(std.mem.trim(u8, fld, " \t")) orelse return error.BadFile; if (cols.pos[idxz] != null) return error.BadFile; cols.pos[idxz] = indx; } inline for (need) |nmzz| { if (cols.pos[fieldIdx(nmzz).?] == null) return error.BadFile; } return cols; }
pub fn csvRow(allo: std.mem.Allocator, line: []const u8, cols: Cols) !Raw { const flds = csvSplit(allo, lineClea(line)) catch return error.BadRowz; if (flds.len > cols.cntz) return error.BadRowz; var raw: Raw = .{}; for (cols.pos, 0..) |maybe, idxz| { const posz = maybe orelse continue; if (posz >= flds.len) continue; setz(&raw, idxz, std.mem.trim(u8, flds[posz], " \t")); } return raw; }
pub fn jsonRow(allo: std.mem.Allocator, line: []const u8) !Raw { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, lineClea(line), .{}) catch return error.BadRowz; if (valu != .object) return error.BadRowz; var raw: Raw = .{}; var iter = valu.object.iterator(); while (iter.next()) |item| { const idxz = fieldIdx(item.key_ptr.*) orelse return error.BadRowz; setz(&raw, idxz, std.mem.trim(u8, try jsonText(allo, item.value_ptr.*), " \t")); } return raw; }
}; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
