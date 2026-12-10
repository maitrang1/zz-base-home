// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only access to the za-zalo-mess store: one row per sender (counts, chats, 1-1 messages, first and last time), and the senders' texts that hold 9+ digits (phone hunt)
// Flo: file check > open read-only > user_version >= 2 + thre/mess tables > sendList > phonText
// I/O: st-mess-rawz.db (caller path) > Send / Text rows (arena owned); NoMess when missing, MessSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .verz = 2, .tabz = "SELECT COUNT(*) FROM sqlite_master WHERE type='table' AND name IN ('thre','mess');", .maxz = 200_000 };
pub const Send = struct { acct: []const u8, from: []const u8, name: []const u8, msgz: i64, text: i64, phot: i64, thre: i64, dmzz: i64, frst: i64, last: i64 };
pub const Text = struct { acct: []const u8, from: []const u8, text: []const u8 };
// '', 'me' and 'undefined' are the store's own account or broken rows, not people
const SQ = .{ .send = "SELECT m.acct, m.from_iden, MAX(m.from_name), COUNT(*), SUM(m.kind='text'), SUM(m.kind='photo'), COUNT(DISTINCT m.thre_iden), SUM(t.grpz=0), MIN(m.time_sent), MAX(m.time_sent) FROM mess m JOIN thre t ON t.acct=m.acct AND t.iden=m.thre_iden WHERE m.from_iden NOT IN ('', 'me', 'undefined') GROUP BY m.acct, m.from_iden ORDER BY COUNT(*) DESC, m.from_iden;", .text = "SELECT acct, from_iden, text FROM mess WHERE kind='text' AND from_iden NOT IN ('', 'me', 'undefined') AND text GLOB '*[0-9][0-9][0-9]*[0-9][0-9][0-9]*[0-9][0-9][0-9]*' LIMIT ?1;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn messOpen(iozz: std.Io, path: [:0]const u8) !sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return error.NoMess; var db = sq.Db.openRo(path) catch return error.NoMess; errdefer db.close(); const verz = db.verGet() catch return error.MessSchema; if (verz < CF.verz) return error.MessSchema; var stm = db.prep(CF.tabz) catch return error.MessSchema; defer stm.fini(); if (!(stm.step() catch return error.MessSchema) or stm.colInt(0) != 2) return error.MessSchema; return db; }
pub fn sendList(allo: std.mem.Allocator, db: *sq.Db) ![]const Send { var stm = db.prep(SQ.send) catch return error.MessSchema; defer stm.fini(); var outp: std.ArrayList(Send) = .empty; while (try stm.step()) try outp.append(allo, .{ .acct = try dupe(allo, &stm, 0), .from = try dupe(allo, &stm, 1), .name = try dupe(allo, &stm, 2), .msgz = stm.colInt(3), .text = stm.colInt(4), .phot = stm.colInt(5), .thre = stm.colInt(6), .dmzz = stm.colInt(7), .frst = stm.colInt(8), .last = stm.colInt(9) }); return outp.items; }
pub fn phonText(allo: std.mem.Allocator, db: *sq.Db) ![]const Text { var stm = db.prep(SQ.text) catch return error.MessSchema; defer stm.fini(); try stm.bindInt(1, CF.maxz); var outp: std.ArrayList(Text) = .empty; while (try stm.step()) try outp.append(allo, .{ .acct = try dupe(allo, &stm, 0), .from = try dupe(allo, &stm, 1), .text = try dupe(allo, &stm, 2) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
