// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Report DB access: open + migrate + profile check, save a report as a new version (same body as the last = not saved); read-only brief, list, show
// Flo: open > migr STEP > metz.prof = wr-repo-week > save (last body equal? > vers + 1)
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-repo-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "wr-repo-week" };
pub const Repo = struct { week: []const u8, vers: i64, made: i64, body: []const u8 = "", json: []const u8 = "" };
pub const Brief = struct { weks: i64 = 0, vers: i64 = 0, last: []const u8 = "", made: i64 = 0 };
const SQ = .{ .last = "SELECT vers, body FROM repo WHERE week=? ORDER BY vers DESC LIMIT 1;", .radd = "INSERT INTO repo(week, vers, time_made, body, json) VALUES(?,?,?,?,?);", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.brf1 = "SELECT COUNT(DISTINCT week), COUNT(*) FROM repo;", .brf2 = "SELECT week, time_made FROM repo ORDER BY time_made DESC, week DESC LIMIT 1;", .list = "SELECT week, vers, time_made, body FROM repo_fina LIMIT ?1;", .show = "SELECT week, vers, time_made, body, json FROM repo_fina WHERE week=?1;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
// the new version number, or 0 when the body is the same as the last saved one (nothing saved)
pub fn save(self: *Out, week: []const u8, body: []const u8, json: []const u8, nowz: i64) !i64 { var vers: i64 = 0; { var stm = try self.db.prep(SQ.last); defer stm.fini(); try stm.bindText(1, week); if (try stm.step()) { if (std.mem.eql(u8, stm.colText(1), body)) return 0; vers = stm.colInt(0); } } var stm = try self.db.prep(SQ.radd); defer stm.fini(); try stm.bindText(1, week); try stm.bindInt(2, vers + 1); try stm.bindInt(3, nowz); try stm.bindText(4, body); try stm.bindText(5, json); _ = try stm.step(); return vers + 1; }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, valu); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(allo: std.mem.Allocator, path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.weks = st1.colInt(0); outp.vers = st1.colInt(1); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.last = try dupe(allo, &st2, 0); outp.made = st2.colInt(1); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, maxz: u32) ![]const Repo { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try stm.bindInt(1, maxz); var outp: std.ArrayList(Repo) = .empty; while (try stm.step()) { const body = stm.colText(3); const head = body[0 .. std.mem.indexOfScalar(u8, body, '\n') orelse body.len]; try outp.append(allo, .{ .week = try dupe(allo, &stm, 0), .vers = stm.colInt(1), .made = stm.colInt(2), .body = try allo.dupe(u8, head) }); } return outp.items; }
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, week: []const u8) !Repo { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.show) catch return error.OutSchema; defer stm.fini(); try stm.bindText(1, week); if (!try stm.step()) return error.NoShow; return .{ .week = try dupe(allo, &stm, 0), .vers = stm.colInt(1), .made = stm.colInt(2), .body = try dupe(allo, &stm, 3), .json = try dupe(allo, &stm, 4) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
