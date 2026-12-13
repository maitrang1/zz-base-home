// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the sources (read-only): pm products and their chats, Zalo group names, one spec sheet field
// Flo: file there? > open read-only > shape check (prepare) > rows
// I/O: DB path > Prod / Post / Pair rows (arena owned); No* when the file is missing, *Schema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Prod = struct { priv: []const u8, publ: []const u8, stat: []const u8 = "", bran: []const u8 = "", modl: []const u8 = "", year: i64 = 0, trim: []const u8 = "", engn: []const u8 = "", seller: []const u8 = "", pric: i64 = 0, spec: []const u8 = "" };
pub const Post = struct { priv: []const u8, chat: []const u8 };
pub const Pair = struct { keyz: []const u8, valu: []const u8 };
// a chat is one (acct, thread) pair; 0x1f joins the two
const SQ = .{ .prod = "SELECT prod_priv, prod_publ, stat, bran, modl, year, trim, engn, from_name, pric_publ, spec_iden FROM prod_fina ORDER BY prod_priv;", .post = "SELECT DISTINCT prod_priv, acct || char(31) || thre_iden FROM sigh ORDER BY 1, 2;", .grup = "SELECT acct || char(31) || iden, name FROM thre WHERE grpz = 1;", .shet = "SELECT e.spec_iden, e.valu FROM spev e JOIN spec s ON s.spec_iden = e.spec_iden WHERE s.here = 1 AND e.name = ?1;" };
fn dbRo(iozz: std.Io, path: [:0]const u8, miss: anyerror, badz: anyerror) !sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return miss; return sq.Db.openRo(path) catch return badz; }
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, indx: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(indx)); }
pub fn prodList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Prod { var db = try dbRo(iozz, path, error.NoPm, error.PmSchema); defer db.close(); var stm = db.prep(SQ.prod) catch return error.PmSchema; defer stm.fini(); var outp: std.ArrayList(Prod) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .publ = try dupe(allo, &stm, 1), .stat = try dupe(allo, &stm, 2), .bran = try dupe(allo, &stm, 3), .modl = try dupe(allo, &stm, 4), .year = stm.colInt(5), .trim = try dupe(allo, &stm, 6), .engn = try dupe(allo, &stm, 7), .seller = try dupe(allo, &stm, 8), .pric = stm.colInt(9), .spec = try dupe(allo, &stm, 10) }); return outp.items; }
pub fn postList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Post { var db = try dbRo(iozz, path, error.NoPm, error.PmSchema); defer db.close(); var stm = db.prep(SQ.post) catch return error.PmSchema; defer stm.fini(); var outp: std.ArrayList(Post) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .chat = try dupe(allo, &stm, 1) }); return outp.items; }
pub fn groupList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8) ![]const Pair { var db = try dbRo(iozz, path, error.NoZalo, error.ZaloSchema); defer db.close(); var stm = db.prep(SQ.grup) catch return error.ZaloSchema; defer stm.fini(); var outp: std.ArrayList(Pair) = .empty; while (try stm.step()) try outp.append(allo, .{ .keyz = try dupe(allo, &stm, 0), .valu = try dupe(allo, &stm, 1) }); return outp.items; }
pub fn sheetList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8, name: []const u8) ![]const Pair { var db = try dbRo(iozz, path, error.NoSpec, error.SpecSchema); defer db.close(); var stm = db.prep(SQ.shet) catch return error.SpecSchema; defer stm.fini(); try stm.bindText(1, name); var outp: std.ArrayList(Pair) = .empty; while (try stm.step()) try outp.append(allo, .{ .keyz = try dupe(allo, &stm, 0), .valu = try dupe(allo, &stm, 1) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
