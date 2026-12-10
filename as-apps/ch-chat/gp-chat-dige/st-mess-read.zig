// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only access to the za-zalo-mess store: chats with messages in a time window, and their messages
// Flo: file check > open read-only > user_version >= 2 + thre/mess tables > threList (window) > messList (one chat, oldest first)
// I/O: st-mess-rawz.db (caller path) > Thre / Mess rows (arena owned); NoMess when missing, MessSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .verz = 2, .tabz = "SELECT COUNT(*) FROM sqlite_master WHERE type='table' AND name IN ('thre','mess');", .maxz = 100_000 };
pub const Thre = struct { acct: []const u8, iden: []const u8, name: []const u8, grpz: bool, cnt: i64 };
pub const Mess = struct { from: []const u8, name: []const u8, tsms: i64, kind: []const u8, text: []const u8 };
const SQ = .{ .thre = "SELECT t.acct, t.iden, t.name, t.grpz, COUNT(*) FROM thre t JOIN mess m ON m.acct=t.acct AND m.thre_iden=t.iden WHERE m.time_sent>=?1 AND m.time_sent<?2 AND (?3=0 OR t.grpz=1) GROUP BY t.acct, t.iden ORDER BY COUNT(*) DESC, t.iden;", .mess = "SELECT from_iden, from_name, time_sent, kind, text FROM mess WHERE acct=?1 AND thre_iden=?2 AND time_sent>=?3 AND time_sent<?4 ORDER BY time_sent, mess_iden LIMIT ?5;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn messOpen(iozz: std.Io, path: [:0]const u8) !sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return error.NoMess; var db = sq.Db.openRo(path) catch return error.NoMess; errdefer db.close(); const verz = db.verGet() catch return error.MessSchema; if (verz < CF.verz) return error.MessSchema; var stm = db.prep(CF.tabz) catch return error.MessSchema; defer stm.fini(); if (!(stm.step() catch return error.MessSchema) or stm.colInt(0) != 2) return error.MessSchema; return db; }
// chats with at least one message in [from, toto), busiest first; grpz = groups only
pub fn threList(allo: std.mem.Allocator, db: *sq.Db, from: i64, toto: i64, grpz: bool) ![]const Thre { var stm = db.prep(SQ.thre) catch return error.MessSchema; defer stm.fini(); try stm.bindInt(1, from); try stm.bindInt(2, toto); try stm.bindInt(3, @intFromBool(grpz)); var outp: std.ArrayList(Thre) = .empty; while (try stm.step()) try outp.append(allo, .{ .acct = try dupe(allo, &stm, 0), .iden = try dupe(allo, &stm, 1), .name = try dupe(allo, &stm, 2), .grpz = stm.colInt(3) != 0, .cnt = stm.colInt(4) }); return outp.items; }
pub fn messList(allo: std.mem.Allocator, db: *sq.Db, acct: []const u8, iden: []const u8, from: i64, toto: i64) ![]const Mess { var stm = db.prep(SQ.mess) catch return error.MessSchema; defer stm.fini(); try stm.bindText(1, acct); try stm.bindText(2, iden); try stm.bindInt(3, from); try stm.bindInt(4, toto); try stm.bindInt(5, CF.maxz); var outp: std.ArrayList(Mess) = .empty; while (try stm.step()) try outp.append(allo, .{ .from = try dupe(allo, &stm, 0), .name = try dupe(allo, &stm, 1), .tsms = stm.colInt(2), .kind = try dupe(allo, &stm, 3), .text = try dupe(allo, &stm, 4) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
