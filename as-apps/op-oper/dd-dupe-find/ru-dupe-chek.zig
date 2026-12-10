// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: chek: read-only full recount: every live pb listing has a listing + group row, group sizes add up, at most one pric_lowe per group, pair labels fit their scores, every pb sold line has a row
// Flo: pb listings + sold lines (read-only) > our DB (read-only) > findings (kind + id, up to 20 kept, all counted)
// I/O: Args (caller) > Chek; never writes
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const sr = @import("st-srcz-read.zig"); const ob = @import("st-dupe-sqli.zig");
const CF = .{ .keep = 20 };
pub const Args = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, nich: []const u8 };
pub const Find = struct { kind: []const u8, iden: []const u8 };
pub const Chek = struct { nich: []const u8, built: bool = false, bund: u32 = 0, sold_line: u32 = 0, miss: u32 = 0, find: []const Find = &.{} };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
const Note = struct { allo: std.mem.Allocator, list: std.ArrayList(Find) = .empty, cnt: u32 = 0, fn add(self: *Note, kind: []const u8, iden: []const u8) !void { self.cnt += 1; if (self.list.items.len < CF.keep) try self.list.append(self.allo, .{ .kind = kind, .iden = try self.allo.dupe(u8, iden) }); } };
fn listDo(note: *Note, dbzz: *sq.Db, sqlz: [:0]const u8, kind: []const u8, bind: ?[]const u8) !void { var stm = try dbzz.prep(sqlz); defer stm.fini(); if (bind) |one| try stm.bindText(1, one); while (try stm.step()) try note.add(kind, stm.colText(0)); }
fn labl(nich: cfgz.Nich, scor: i64) []const u8 { if (scor >= nich.scor_higz) return "dupl"; if (scor >= nich.scor_lowz) return "same"; return "uniq"; }
pub fn chekRun(a: Args) !Chek { const nich = try cfgz.nichFind(a.conf, a.nich); var chk: Chek = .{ .nich = a.nich }; var bdbz = try sr.bundOpen(a.allo, a.iozz, a.dirs.bunz, a.nich); defer bdbz.close(); const bunz = try sr.bundList(a.allo, &bdbz); const evnz = try sr.evntList(a.allo, &bdbz); var note: Note = .{ .allo = a.allo };
if (!fileHas(a.iozz, a.dirs.outz)) { for (bunz) |one| { if (!std.mem.eql(u8, one.stat, "recl")) { chk.bund += 1; try note.add("bund", one.iden); } } chk.miss = note.cnt; chk.find = note.list.items; return chk; } chk.built = true; var dbzz = sq.Db.openRo(a.dirs.outz) catch return error.OutSchema; defer dbzz.close(); const verz = dbzz.verGet() catch 0; if (verz != ob.STEP.len) return error.OutSchema;
var bst = try dbzz.prep("SELECT (SELECT here FROM bund WHERE bund_iden=?1), (SELECT COUNT(*) FROM clus WHERE bund_iden=?1);"); defer bst.fini(); for (bunz) |one| { if (std.mem.eql(u8, one.stat, "recl")) continue; chk.bund += 1; bst.reset(); try bst.bindText(1, one.iden); _ = try bst.step(); if (bst.colNull(0) or bst.colInt(0) != 1 or bst.colInt(1) != 1) try note.add("bund", one.iden); }
try listDo(&note, &dbzz, "SELECT c.clus_iden FROM clus c JOIN bund b ON b.bund_iden=c.bund_iden WHERE b.here=1 GROUP BY c.clus_iden HAVING COUNT(*) <> MAX(c.clus_size) OR COUNT(*) <> MIN(c.clus_size);", "size", null); try listDo(&note, &dbzz, "SELECT c.clus_iden FROM clus c JOIN bund b ON b.bund_iden=c.bund_iden WHERE b.here=1 AND c.pric_lowe=1 GROUP BY c.clus_iden HAVING COUNT(*) > 1;", "lowe", null); try listDo(&note, &dbzz, "SELECT c.bund_iden FROM clus c JOIN bund b ON b.bund_iden=c.bund_iden WHERE b.here=1 AND c.pric_lowe=1 AND (c.sold=1 OR c.clus_size<2);", "lowe", null);
var pst = try dbzz.prep("SELECT bund_one, scor, labl, whyz FROM pair;"); defer pst.fini(); while (try pst.step()) { if (std.mem.eql(u8, pst.colText(3), "repo")) continue; if (!std.mem.eql(u8, pst.colText(2), labl(nich, pst.colInt(1)))) try note.add("labl", pst.colText(0)); }
var sst = try dbzz.prep("SELECT COUNT(*) FROM sold WHERE evnt_iden=?;"); defer sst.fini(); for (evnz) |one| { if (!std.mem.eql(u8, one.kind, "sold")) continue; chk.sold_line += 1; sst.reset(); try sst.bindText(1, one.iden); _ = try sst.step(); if (sst.colInt(0) != 1) try note.add("sold", one.iden); } chk.miss = note.cnt; chk.find = note.list.items; return chk; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
