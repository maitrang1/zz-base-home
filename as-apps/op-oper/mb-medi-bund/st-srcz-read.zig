// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The 2 sources, read-only: pb-prod-bund bundles + media members, za-zalo-mess media links + message kind
// Flo: open pb DB (NoBund / BundSchema) > open Zalo store (NoSource / SrcSchema) > bundles, members, links per message
// I/O: 2 SQLite paths (caller) > Bund / Memb / Link rows (arena owned); never writes
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .zsch = 2 };
const SQ = .{ .bund = "SELECT b.bund_iden, b.acct, b.thre_iden, b.from_iden, b.time_frst, b.time_last, b.stat, COALESCE(b.repo_bund, ''), (SELECT COUNT(*) FROM bund_mess m WHERE m.bund_iden = b.bund_iden AND m.kind = 'medi') FROM bund b ORDER BY b.bund_iden;", .memb = "SELECT acct, thre_iden, mess_iden, bund_iden, time_sent, recl FROM bund_mess WHERE kind = 'medi' ORDER BY acct, thre_iden, mess_iden;", .meta = "SELECT valu FROM metz WHERE keyz=?;",
.link = "SELECT seqn, urlz, name FROM medi WHERE acct=? AND thre_iden=? AND mess_iden=? ORDER BY seqn;", .kind = "SELECT kind FROM mess WHERE acct=? AND thre_iden=? AND mess_iden=?;" };
pub const Bund = struct { iden: []const u8, acct: []const u8, thre: []const u8, from: []const u8, frst: i64, last: i64, stat: []const u8, repo: []const u8, ownz: i64 };
pub const Memb = struct { acct: []const u8, thre: []const u8, mess: []const u8, bund: []const u8, time: i64, recl: bool };
pub const Link = struct { seqn: i64, urlz: []const u8, name: []const u8 };
// Zalo message kind > our 4-letter media kind
pub fn kindOf(zalo: []const u8) []const u8 { if (std.mem.eql(u8, zalo, "photo")) return "phot"; if (std.mem.eql(u8, zalo, "video")) return "vide"; if (std.mem.eql(u8, zalo, "file")) return "file"; return "othr"; }
pub const Srcz = struct { bund: sq.Db, zalo: sq.Db, link: sq.Stmt = .{}, kind: sq.Stmt = .{},
fn prepOk(dbzz: *sq.Db, sqlz: [:0]const u8) bool { var stm = dbzz.prep(sqlz) catch return false; stm.fini(); return true; }
// pb DB first: missing = NoBund (build and run pb-prod-bund first), wrong shape = BundSchema; then the Zalo store
pub fn open(iozz: std.Io, bunz: [:0]const u8, srcz: [:0]const u8) !Srcz { _ = std.Io.Dir.cwd().statFile(iozz, bunz, .{}) catch return error.NoBund; var bund = sq.Db.openRo(bunz) catch return error.NoBund; errdefer bund.close(); if (!prepOk(&bund, SQ.bund) or !prepOk(&bund, SQ.memb) or !prepOk(&bund, SQ.meta)) return error.BundSchema;
var zalo = sq.Db.openRo(srcz) catch return error.NoSource; errdefer zalo.close(); const verz = zalo.verGet() catch return error.NoSource; if (verz != CF.zsch) return error.SrcSchema; var self: Srcz = .{ .bund = bund, .zalo = zalo }; self.link = self.zalo.prep(SQ.link) catch return error.SrcSchema; errdefer self.link.fini(); self.kind = self.zalo.prep(SQ.kind) catch return error.SrcSchema; return self; }
pub fn close(self: *Srcz) void { self.link.fini(); self.kind.fini(); self.bund.close(); self.zalo.close(); }
pub fn bundMeta(self: *Srcz, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.bund.prep(SQ.meta); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn bundList(self: *Srcz, allo: std.mem.Allocator) ![]Bund { var stm = try self.bund.prep(SQ.bund); defer stm.fini(); var outp: std.ArrayList(Bund) = .empty; while (try stm.step()) try outp.append(allo, .{ .iden = try dupe(allo, &stm, 0), .acct = try dupe(allo, &stm, 1), .thre = try dupe(allo, &stm, 2), .from = try dupe(allo, &stm, 3), .frst = stm.colInt(4), .last = stm.colInt(5), .stat = try dupe(allo, &stm, 6), .repo = try dupe(allo, &stm, 7), .ownz = stm.colInt(8) }); return outp.items; }
pub fn membList(self: *Srcz, allo: std.mem.Allocator) ![]Memb { var stm = try self.bund.prep(SQ.memb); defer stm.fini(); var outp: std.ArrayList(Memb) = .empty; while (try stm.step()) try outp.append(allo, .{ .acct = try dupe(allo, &stm, 0), .thre = try dupe(allo, &stm, 1), .mess = try dupe(allo, &stm, 2), .bund = try dupe(allo, &stm, 3), .time = stm.colInt(4), .recl = stm.colInt(5) != 0 }); return outp.items; }
// every media link of one message (one row per seqn; an album has several)
pub fn linkList(self: *Srcz, allo: std.mem.Allocator, acct: []const u8, thre: []const u8, mess: []const u8) ![]Link { self.link.reset(); try self.link.bindText(1, acct); try self.link.bindText(2, thre); try self.link.bindText(3, mess); var outp: std.ArrayList(Link) = .empty; while (try self.link.step()) try outp.append(allo, .{ .seqn = self.link.colInt(0), .urlz = try dupe(allo, &self.link, 1), .name = try dupe(allo, &self.link, 2) }); return outp.items; }
pub fn kindGet(self: *Srcz, acct: []const u8, thre: []const u8, mess: []const u8) ![]const u8 { self.kind.reset(); try self.kind.bindText(1, acct); try self.kind.bindText(2, thre); try self.kind.bindText(3, mess); if (!try self.kind.step()) return "othr"; return kindOf(self.kind.colText(0)); } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
