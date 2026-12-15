// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: cars text swap: the partner's own scrubbed copy (pd-prod-desc scrb) instead of the pool's sale copy, only for cars the partner's sort kept (pp-prod-part)
// Flo: ready rows > keep the codes in the partner's sort (memb_fina) > swap the text for the scrb row with stat ok > a car with no ok copy is dropped, never the old text
// I/O: two DB paths (caller, read-only) + rows > rows (arena owned); a missing or unreadable DB = NoSource
// ===================================================================
const std = @import("std"); const sqli = @import("st-post-sqli.zig"); const cars = @import("st-cars-rawz.zig");
const CF = .{ .sync = "FULL", .scrb = "SELECT code, text FROM scrb WHERE stat='ok';", .kept = "SELECT DISTINCT prod_publ FROM memb_fina;" };
pub const Paths = struct { scrb: [:0]const u8, sort: [:0]const u8 };
const Map = std.StringHashMapUnmanaged([]const u8);
fn mapOf(allo: std.mem.Allocator, path: [:0]const u8, busy: u32, sqlz: [:0]const u8, pair: bool) !Map { var dbzz = sqli.Dbzz.open(path, true, busy, CF.sync) catch return error.NoSource; defer dbzz.close(); var stm = dbzz.prep(sqlz) catch return error.NoSource; defer stm.fini(); var outp: Map = .empty; while (try stm.step()) try outp.put(allo, try allo.dupe(u8, stm.colzText(0)), if (pair) try allo.dupe(u8, stm.colzText(1)) else ""); return outp; }
pub fn filt(allo: std.mem.Allocator, paths: Paths, busy: u32, rows: []const cars.Row) ![]const cars.Row { const kept = try mapOf(allo, paths.sort, busy, CF.kept, false); const copy = try mapOf(allo, paths.scrb, busy, CF.scrb, true); var outp: std.ArrayList(cars.Row) = .empty; for (rows) |row| { if (!kept.contains(row.code)) continue; const text = copy.get(row.code) orelse continue; if (text.len == 0) continue; try outp.append(allo, .{ .code = row.code, .text = text }); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
