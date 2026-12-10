// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only sources: pb-prod-bund (listings, their fields, sold lines) and mb-medi-bund (photo links + file sha256)
// Flo: open read-only > shape check (each query prepares, niche matches) > rows (arena owned)
// I/O: SQLite paths (caller) > Bund / Fild / Evnt / Medi rows; never writes; NoBund/BundSchema, NoMedi/MediSchema
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .msch = 2 };
const SQ = .{ .bund = "SELECT bund_iden, acct, from_iden, time_frst, text_join, COALESCE(repo_bund, ''), stat FROM bund ORDER BY bund_iden;", .fild = "SELECT bund_iden, fild, COALESCE(valu, '') FROM bund_fild ORDER BY bund_iden, fild;", .evnt = "SELECT evnt_iden, kind, acct, from_iden, time_sent, text FROM evnt ORDER BY time_sent, evnt_iden;", .meta = "SELECT valu FROM metz WHERE keyz=?;",
.medi = "SELECT acct, thre_iden, mess_iden, seqn, bund_iden, time_sent, urlz, CASE WHEN stat='done' THEN hash ELSE '' END, memb, recl FROM medi WHERE kind='phot' ORDER BY bund_iden, time_sent, seqn;" };
pub const Bund = struct { iden: []const u8, acct: []const u8, from: []const u8, frst: i64, text: []const u8, repo: []const u8, stat: []const u8 };
pub const Fild = struct { bund: []const u8, fild: []const u8, valu: []const u8 };
pub const Evnt = struct { iden: []const u8, kind: []const u8, acct: []const u8, from: []const u8, time: i64, text: []const u8 };
pub const Medi = struct { acct: []const u8, thre: []const u8, mess: []const u8, seqn: i64, bund: []const u8, time: i64, urlz: []const u8, shaz: []const u8, memb: bool, recl: bool };
fn prepOk(dbzz: *sq.Db, sqlz: [:0]const u8) bool { var stm = dbzz.prep(sqlz) catch return false; stm.fini(); return true; }
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn meta(allo: std.mem.Allocator, dbzz: *sq.Db, keyz: []const u8) ![]const u8 { var stm = try dbzz.prep(SQ.meta); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
// pb-prod-bund DB of this niche: missing = NoBund, wrong shape or another niche's = BundSchema
pub fn bundOpen(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8, nich: []const u8) !sq.Db { if (!fileHas(iozz, path)) return error.NoBund; var dbzz = sq.Db.openRo(path) catch return error.NoBund; errdefer dbzz.close(); if (!prepOk(&dbzz, SQ.bund) or !prepOk(&dbzz, SQ.fild) or !prepOk(&dbzz, SQ.evnt) or !prepOk(&dbzz, SQ.meta)) return error.BundSchema; const prof = try meta(allo, &dbzz, "prof"); if (prof.len > 0 and !std.mem.eql(u8, prof, nich)) return error.BundSchema; return dbzz; }
pub fn bundRowi(allo: std.mem.Allocator, dbzz: *sq.Db) ![]const u8 { return meta(allo, dbzz, "rowi"); }
pub fn bundList(allo: std.mem.Allocator, dbzz: *sq.Db) ![]const Bund { var stm = try dbzz.prep(SQ.bund); defer stm.fini(); var outp: std.ArrayList(Bund) = .empty; while (try stm.step()) try outp.append(allo, .{ .iden = try dupe(allo, &stm, 0), .acct = try dupe(allo, &stm, 1), .from = try dupe(allo, &stm, 2), .frst = stm.colInt(3), .text = try dupe(allo, &stm, 4), .repo = try dupe(allo, &stm, 5), .stat = try dupe(allo, &stm, 6) }); return outp.items; }
pub fn fildList(allo: std.mem.Allocator, dbzz: *sq.Db) ![]const Fild { var stm = try dbzz.prep(SQ.fild); defer stm.fini(); var outp: std.ArrayList(Fild) = .empty; while (try stm.step()) try outp.append(allo, .{ .bund = try dupe(allo, &stm, 0), .fild = try dupe(allo, &stm, 1), .valu = try dupe(allo, &stm, 2) }); return outp.items; }
pub fn evntList(allo: std.mem.Allocator, dbzz: *sq.Db) ![]const Evnt { var stm = try dbzz.prep(SQ.evnt); defer stm.fini(); var outp: std.ArrayList(Evnt) = .empty; while (try stm.step()) try outp.append(allo, .{ .iden = try dupe(allo, &stm, 0), .kind = try dupe(allo, &stm, 1), .acct = try dupe(allo, &stm, 2), .from = try dupe(allo, &stm, 3), .time = stm.colInt(4), .text = try dupe(allo, &stm, 5) }); return outp.items; }
// mb-medi-bund DB of this niche: missing = NoMedi; older than schema 2, wrong shape or another niche's = MediSchema
pub fn mediOpen(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8, nich: []const u8) !sq.Db { if (!fileHas(iozz, path)) return error.NoMedi; var dbzz = sq.Db.openRo(path) catch return error.NoMedi; errdefer dbzz.close(); const verz = dbzz.verGet() catch return error.MediSchema; if (verz < CF.msch or !prepOk(&dbzz, SQ.medi) or !prepOk(&dbzz, SQ.meta)) return error.MediSchema; const prof = try meta(allo, &dbzz, "prof"); if (prof.len > 0 and !std.mem.eql(u8, prof, nich)) return error.MediSchema; return dbzz; }
pub fn mediList(allo: std.mem.Allocator, dbzz: *sq.Db) ![]const Medi { var stm = try dbzz.prep(SQ.medi); defer stm.fini(); var outp: std.ArrayList(Medi) = .empty; while (try stm.step()) try outp.append(allo, .{ .acct = try dupe(allo, &stm, 0), .thre = try dupe(allo, &stm, 1), .mess = try dupe(allo, &stm, 2), .seqn = stm.colInt(3), .bund = try dupe(allo, &stm, 4), .time = stm.colInt(5), .urlz = try dupe(allo, &stm, 6), .shaz = try dupe(allo, &stm, 7), .memb = stm.colInt(8) != 0, .recl = stm.colInt(9) != 0 }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
