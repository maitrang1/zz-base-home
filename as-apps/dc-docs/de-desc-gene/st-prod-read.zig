// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only source: pm-prod-mast products (view prod_fina) with their public price, trim and engine, the newest post's fields (gear, odo unit) and the sheet link (spec_iden, spec_fall); the seller's private price is never read
// Flo: open read-only > shape check (schema 4+, query prepares, prof = niche) > one Fact per product, newest first
// I/O: pm SQLite path + niche (caller) > Fact rows (arena owned); never writes; NoProd / ProdSchema
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const tmpl = @import("ru-copy-tmpl.zig");
const CF = .{ .vers = 4 };
const SQ = .{ .prod = "SELECT p.prod_priv, p.prod_publ, p.stat, p.bran, p.modl, p.year, p.kmzz, p.text, COALESCE((SELECT s.fild FROM sigh s WHERE s.prod_priv = p.prod_priv ORDER BY s.time_frst DESC, s.bund_iden DESC LIMIT 1), ''), p.spec_iden, p.spec_fall, p.pric_publ, p.trim, p.engn FROM prod_fina p ORDER BY p.time_last DESC, p.prod_priv;", .meta = "SELECT valu FROM metz WHERE keyz='prof';" };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn prepOk(dbzz: *sq.Db, sqlz: [:0]const u8) bool { var stm = dbzz.prep(sqlz) catch return false; stm.fini(); return true; }
fn profOk(dbzz: *sq.Db, nich: []const u8) bool { var stm = dbzz.prep(SQ.meta) catch return false; defer stm.fini(); const have = stm.step() catch return false; if (!have) return true; return std.mem.eql(u8, stm.colText(0), nich); }
pub fn prodOpen(iozz: std.Io, path: [:0]const u8, nich: []const u8) !sq.Db { if (!fileHas(iozz, path)) return error.NoProd; var dbzz = sq.Db.openRo(path) catch return error.NoProd; errdefer dbzz.close(); const verz = dbzz.verGet() catch return error.ProdSchema; if (verz < CF.vers or !prepOk(&dbzz, SQ.prod) or !profOk(&dbzz, nich)) return error.ProdSchema; return dbzz; }
// one key of pb's field JSON as text ("" when missing or not text)
fn fildText(allo: std.mem.Allocator, root: ?std.json.Value, keyz: []const u8) ![]const u8 { const objz = root orelse return ""; if (objz != .object) return ""; const valu = objz.object.get(keyz) orelse return ""; if (valu != .string) return ""; return allo.dupe(u8, valu.string); }
// the newest post's gear and odo unit
pub fn factOf(allo: std.mem.Allocator, fild: []const u8) !struct { gear: []const u8, unit: []const u8 } { const root: ?std.json.Value = if (fild.len > 0) std.json.parseFromSliceLeaky(std.json.Value, allo, fild, .{}) catch null else null; const unit = try fildText(allo, root, "km_unit"); return .{ .gear = try fildText(allo, root, "gear"), .unit = if (unit.len > 0) unit else "km" }; }
pub fn factList(allo: std.mem.Allocator, dbzz: *sq.Db) ![]tmpl.Fact { var stm = try dbzz.prep(SQ.prod); defer stm.fini(); var outp: std.ArrayList(tmpl.Fact) = .empty; while (try stm.step()) { const more = try factOf(allo, stm.colText(8)); try outp.append(allo, .{ .priv = try allo.dupe(u8, stm.colText(0)), .publ = try allo.dupe(u8, stm.colText(1)), .stat = try allo.dupe(u8, stm.colText(2)), .bran = try allo.dupe(u8, stm.colText(3)), .modl = try allo.dupe(u8, stm.colText(4)), .year = stm.colInt(5), .kmzz = stm.colInt(6), .text = try allo.dupe(u8, stm.colText(7)), .pric = stm.colInt(11), .trim = try allo.dupe(u8, stm.colText(12)), .engn = try allo.dupe(u8, stm.colText(13)), .gear = more.gear, .unit = more.unit, .spec = .{ .iden = try allo.dupe(u8, stm.colText(9)), .fall = stm.colInt(10) != 0 } }); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
