// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Hand-written SQLite C bindings, one shared set of types
// Flo: hand-written extern block for the ~20 SQLite calls used (no @cImport in 0.17) > re-export as `c`
// I/O: none > pub const c
// ===================================================================
pub const c = struct {
pub const sqlite3 = opaque {};
pub const sqlite3_stmt = opaque {};
pub const SQLITE_OK: c_int = 0;
pub const SQLITE_BUSY: c_int = 5;
pub const SQLITE_CONSTRAINT: c_int = 19;
pub const SQLITE_ROW: c_int = 100;
pub const SQLITE_DONE: c_int = 101;
pub const SQLITE_OPEN_READONLY: c_int = 1;
pub const SQLITE_OPEN_READWRITE: c_int = 2;
pub const SQLITE_OPEN_CREATE: c_int = 4;
pub const SQLITE_CONSTRAINT_PRIMARYKEY: c_int = 1555;
pub const SQLITE_CONSTRAINT_UNIQUE: c_int = 2067;
pub extern fn sqlite3_open_v2(path: [*:0]const u8, out2: *?*sqlite3, flag: c_int, vfsz: ?[*:0]const u8) c_int;
pub extern fn sqlite3_close(hndz: ?*sqlite3) c_int;
pub extern fn sqlite3_exec(hndz: ?*sqlite3, sqlz: [*:0]const u8, back: ?*const anyopaque, argz: ?*anyopaque, errz: ?*?[*:0]u8) c_int;
pub extern fn sqlite3_prepare_v2(hndz: ?*sqlite3, sqlz: [*:0]const u8, lenz: c_int, out2: *?*sqlite3_stmt, tail: ?*?[*:0]const u8) c_int;
pub extern fn sqlite3_bind_text(stmz: ?*sqlite3_stmt, indx: c_int, text: [*]const u8, lenz: c_int, dest: ?*const anyopaque) c_int;
pub extern fn sqlite3_bind_int64(stmz: ?*sqlite3_stmt, indx: c_int, valu: i64) c_int;
pub extern fn sqlite3_step(stmz: ?*sqlite3_stmt) c_int;
pub extern fn sqlite3_column_text(stmz: ?*sqlite3_stmt, indx: c_int) ?[*]const u8;
pub extern fn sqlite3_column_int64(stmz: ?*sqlite3_stmt, indx: c_int) i64;
pub extern fn sqlite3_reset(stmz: ?*sqlite3_stmt) c_int;
pub extern fn sqlite3_clear_bindings(stmz: ?*sqlite3_stmt) c_int;
pub extern fn sqlite3_finalize(stmz: ?*sqlite3_stmt) c_int;
pub extern fn sqlite3_changes(hndz: ?*sqlite3) c_int;
pub extern fn sqlite3_extended_errcode(hndz: ?*sqlite3) c_int;
pub extern fn sqlite3_db_handle(stmz: ?*sqlite3_stmt) ?*sqlite3;
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
