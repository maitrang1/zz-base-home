// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Export lines: one partner as a CSV row or a JSONL object, same names as import
// Flo: partner row > pick columns (core or full) > escape > one line without the newline
// I/O: rows.Part + full flag > line text (allocator owned)
// ===================================================================
const std = @import("std"); const rows = @import("st-part-rows.zig");
const Core = struct { mail: []const u8, full_name: ?[]const u8 = null, phon: ?[]const u8 = null, meta: ?std.json.Value = null, host: ?[]const u8 = null };
const Full = struct { mail: []const u8, full_name: ?[]const u8 = null, phon: ?[]const u8 = null, meta: ?std.json.Value = null, host: ?[]const u8 = null, publ_iden: []const u8, stat: []const u8, verz: i64, cret: i64, updt: i64 };
pub fn csvHead(full: bool) []const u8 { return if (full) "mail,full_name,phon,meta,host,publ_iden,stat,verz,cret,updt" else "mail,full_name,phon,meta,host"; }
fn cellPut(allo: std.mem.Allocator, outp: *std.ArrayList(u8), text: []const u8) !void { if (std.mem.indexOfAny(u8, text, ",\"\r\n") == null) return outp.appendSlice(allo, text); try outp.append(allo, '"'); for (text) |chrz| { if (chrz == '"') try outp.append(allo, '"'); try outp.append(allo, chrz); } try outp.append(allo, '"'); }
pub fn csvLine(allo: std.mem.Allocator, part: rows.Part, full: bool) ![]const u8 { var outp: std.ArrayList(u8) = .empty; try cellPut(allo, &outp, part.emal); try outp.append(allo, ','); try cellPut(allo, &outp, part.name); try outp.append(allo, ','); try cellPut(allo, &outp, part.phon); try outp.append(allo, ','); if (!std.mem.eql(u8, part.meta, "{}")) try cellPut(allo, &outp, part.meta); try outp.append(allo, ','); try cellPut(allo, &outp, part.host); if (full) { try outp.append(allo, ','); try cellPut(allo, &outp, part.pubi); try outp.append(allo, ','); try cellPut(allo, &outp, part.stat); try outp.print(allo, ",{d},{d},{d}", .{ part.verz, part.cret, part.updt }); } return outp.items; }
fn nonEmpt(text: []const u8) ?[]const u8 { return if (text.len == 0) null else text; }
pub fn jsonLine(allo: std.mem.Allocator, part: rows.Part, full: bool) ![]const u8 { const meta: ?std.json.Value = if (part.meta.len == 0 or std.mem.eql(u8, part.meta, "{}")) null else try std.json.parseFromSliceLeaky(std.json.Value, allo, part.meta, .{}); const opts: std.json.Stringify.Options = .{ .emit_null_optional_fields = false }; if (full) return std.json.Stringify.valueAlloc(allo, Full{ .mail = part.emal, .full_name = nonEmpt(part.name), .phon = nonEmpt(part.phon), .meta = meta, .host = nonEmpt(part.host), .publ_iden = part.pubi, .stat = part.stat, .verz = part.verz, .cret = part.cret, .updt = part.updt }, opts); return std.json.Stringify.valueAlloc(allo, Core{ .mail = part.emal, .full_name = nonEmpt(part.name), .phon = nonEmpt(part.phon), .meta = meta, .host = nonEmpt(part.host) }, opts); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
