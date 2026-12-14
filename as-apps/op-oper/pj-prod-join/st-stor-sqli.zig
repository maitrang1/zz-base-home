// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Thin SQLite wrapper: open (read-write, read-only or URI), exec, statements
// Flo: open (WAL), openRo, or openUri (WAL only when the caller asks) > exec or prepare > bind > step > read columns > finalize > close
// I/O: SQL text + bound values (caller) > rows (SQLite file)
// ===================================================================
const std = @import("std");
const c = struct { pub const sqlite3 = opaque {}; pub const sqlite3_stmt = opaque {}; pub const SQLITE_OK: c_int = 0; pub const SQLITE_ROW: c_int = 100; pub const SQLITE_DONE: c_int = 101; pub extern fn sqlite3_open(path: [*:0]const u8, out: *?*sqlite3) c_int; pub extern fn sqlite3_open_v2(path: [*:0]const u8, out: *?*sqlite3, flag: c_int, vfsz: ?[*:0]const u8) c_int; pub const SQLITE_OPEN_READONLY: c_int = 1; pub const SQLITE_OPEN_READWRITE: c_int = 2; pub const SQLITE_OPEN_CREATE: c_int = 4; pub const SQLITE_OPEN_URI: c_int = 64; pub extern fn sqlite3_close(hnd: ?*sqlite3) c_int; pub extern fn sqlite3_busy_timeout(hnd: ?*sqlite3, mill: c_int) c_int; pub extern fn sqlite3_exec(hnd: ?*sqlite3, sqlz: [*:0]const u8, back: ?*const anyopaque, arg: ?*anyopaque, errz: ?*?[*:0]u8) c_int; pub extern fn sqlite3_prepare_v2(hnd: ?*sqlite3, sqlz: [*:0]const u8, lenz: c_int, out: *?*sqlite3_stmt, tail: ?*?[*:0]const u8) c_int; pub extern fn sqlite3_bind_text(stm: ?*sqlite3_stmt, indx: c_int, text: [*]const u8, lenz: c_int, dest: ?*const anyopaque) c_int; pub extern fn sqlite3_bind_int64(stm: ?*sqlite3_stmt, indx: c_int, valu: i64) c_int; pub extern fn sqlite3_step(stm: ?*sqlite3_stmt) c_int; pub extern fn sqlite3_column_text(stm: ?*sqlite3_stmt, indx: c_int) ?[*]const u8; pub extern fn sqlite3_column_bytes(stm: ?*sqlite3_stmt, indx: c_int) c_int; pub extern fn sqlite3_column_int64(stm: ?*sqlite3_stmt, indx: c_int) i64; pub extern fn sqlite3_column_type(stm: ?*sqlite3_stmt, indx: c_int) c_int; pub const SQLITE_NULL: c_int = 5; pub extern fn sqlite3_finalize(stm: ?*sqlite3_stmt) c_int; };
const CF = .{ .busy = 5000, .walz = "PRAGMA journal_mode=WAL;PRAGMA synchronous=NORMAL;PRAGMA foreign_keys=ON;" };
const TRAN: ?*const anyopaque = @ptrFromInt(std.math.maxInt(usize));
pub const Stmt = struct { hand: ?*c.sqlite3_stmt = null,
pub fn bindText(self: *Stmt, indx: c_int, text: []const u8) !void { if (c.sqlite3_bind_text(self.hand, indx, text.ptr, @intCast(text.len), TRAN) != c.SQLITE_OK) return error.SqliBind; }
pub fn bindInt(self: *Stmt, indx: c_int, valu: i64) !void { if (c.sqlite3_bind_int64(self.hand, indx, valu) != c.SQLITE_OK) return error.SqliBind; }
pub fn step(self: *Stmt) !bool { const retn = c.sqlite3_step(self.hand); if (retn == c.SQLITE_ROW) return true; if (retn == c.SQLITE_DONE) return false; return error.SqliStep; }
pub fn colText(self: *Stmt, indx: c_int) []const u8 { const ptrz = c.sqlite3_column_text(self.hand, indx) orelse return ""; const lenz: usize = @intCast(c.sqlite3_column_bytes(self.hand, indx)); return ptrz[0..lenz]; }
pub fn colInt(self: *Stmt, indx: c_int) i64 { return c.sqlite3_column_int64(self.hand, indx); }
pub fn colNull(self: *Stmt, indx: c_int) bool { return c.sqlite3_column_type(self.hand, indx) == c.SQLITE_NULL; }
pub fn fini(self: *Stmt) void { if (self.hand != null) _ = c.sqlite3_finalize(self.hand); self.hand = null; } };
pub const Db = struct { hand: ?*c.sqlite3 = null,
pub fn open(path: [:0]const u8) !Db { var hand: ?*c.sqlite3 = null; if (c.sqlite3_open(path.ptr, &hand) != c.SQLITE_OK) { _ = c.sqlite3_close(hand); return error.SqliOpen; } var self: Db = .{ .hand = hand }; errdefer self.close(); _ = c.sqlite3_busy_timeout(hand, CF.busy); try self.wal(); return self; }
pub fn openRo(path: [:0]const u8) !Db { var hand: ?*c.sqlite3 = null; if (c.sqlite3_open_v2(path.ptr, &hand, c.SQLITE_OPEN_READONLY, null) != c.SQLITE_OK) { _ = c.sqlite3_close(hand); return error.SqliOpen; } _ = c.sqlite3_busy_timeout(hand, CF.busy); return .{ .hand = hand }; }
// read-write with URI names allowed, so ATTACH can open a source with mode=ro; changes nothing until wal() or a write
pub fn openUri(path: [:0]const u8) !Db { var hand: ?*c.sqlite3 = null; if (c.sqlite3_open_v2(path.ptr, &hand, c.SQLITE_OPEN_READWRITE | c.SQLITE_OPEN_CREATE | c.SQLITE_OPEN_URI, null) != c.SQLITE_OK) { _ = c.sqlite3_close(hand); return error.SqliOpen; } _ = c.sqlite3_busy_timeout(hand, CF.busy); return .{ .hand = hand }; }
pub fn wal(self: *Db) !void { try self.exec(CF.walz); }
pub fn close(self: *Db) void { if (self.hand != null) _ = c.sqlite3_close(self.hand); self.hand = null; }
pub fn exec(self: *Db, sqlz: [:0]const u8) !void { if (c.sqlite3_exec(self.hand, sqlz.ptr, null, null, null) != c.SQLITE_OK) return error.SqliExec; }
pub fn prep(self: *Db, sqlz: [:0]const u8) !Stmt { var hand: ?*c.sqlite3_stmt = null; if (c.sqlite3_prepare_v2(self.hand, sqlz.ptr, -1, &hand, null) != c.SQLITE_OK) return error.SqliPrep; return .{ .hand = hand }; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
