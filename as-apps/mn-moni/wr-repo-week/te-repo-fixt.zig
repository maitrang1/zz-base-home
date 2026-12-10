// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with a fake qp-post-queu DB (item + evnt in and out of the week), fake fb-face-webs accounts (one with ledger + actions, one without tables, one folder with no DB), make runner
// Flo: init > seed > make (dry, live) > counts on the report DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files; never the real data root
// Run: used by ru-repo-main-test.zig, te-exez-repo-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const wk = @import("ru-week-calc.zig"); const rr = @import("ru-repo-main.zig");
pub const PART = "pa_test01"; pub const FOLD = "a000/b000/c000";
// week 2026-W49 in UTC: Monday 2026-11-30 00:00 to 2026-12-07 00:00; NOW = Wednesday 2026-12-09 12:00 (the last full week = W49)
pub const MOND: i64 = 1_795_996_800_000; pub const DAY: i64 = 86_400_000; pub const NOW: i64 = MOND + 9 * DAY + DAY / 2;
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", absz: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); self.absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const tena = try self.at("part"); const fbac = try self.at("part/fb/acct");
self.conf = .{ .data_loca_wind = tena, .data_loca_unix = tena, .part_iden = PART, .part_fold = FOLD, .fbzz_acct_wind = fbac, .fbzz_acct_unix = fbac, .utcz_mins = 0 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
pub fn at(self: *Fx, rela: []const u8) ![]const u8 { const aa = self.ar.allocator(); var part: std.ArrayList([]const u8) = .empty; try part.append(aa, self.absz); var iter = std.mem.splitScalar(u8, rela, '/'); while (iter.next()) |one| try part.append(aa, one); return std.fs.path.join(aa, part.items); }
fn dbAt(self: *Fx, path: []const u8) !sq.Db { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); return sq.Db.open(try self.ar.allocator().dupeSentinel(u8, path, 0)); }
// qp: 3 items (2 slot, 1 sent); events: in W49 new x2 + slot x1 on fbmp, 1 sent on zlgr; before and after W49 one each (not counted)
pub fn qpSeed(self: *Fx) !void { var db = try self.dbAt(self.dirz.qpzz[0].path); defer db.close(); const aa = self.ar.allocator(); try db.exec("CREATE TABLE item(prod_priv TEXT, chan TEXT, stat TEXT); CREATE TABLE evnt(rowi INTEGER PRIMARY KEY, kind TEXT, chan TEXT, time_made INTEGER); INSERT INTO item VALUES('p1','fbmp','slot'),('p2','fbmp','slot'),('p3','zlgr','sent');");
const rows = [_]struct { []const u8, []const u8, i64 }{ .{ "new", "fbmp", MOND }, .{ "new", "fbmp", MOND + DAY }, .{ "slot", "fbmp", MOND + 6 * DAY }, .{ "sent", "zlgr", MOND + 7 * DAY - 1 }, .{ "new", "fbmp", MOND - 1 }, .{ "new", "fbmp", MOND + 7 * DAY } }; for (rows) |one| try db.exec(try std.fmt.allocPrintSentinel(aa, "INSERT INTO evnt(kind, chan, time_made) VALUES('{s}','{s}',{d});", .{ one[0], one[1], one[2] }, 0)); }
// fb: main = 2 listed in W49 (1 later sold in W49), 1 old live; 3 actions in W49 + 1 outside · bare = a DB with no tables · empty = a folder with no DB (not an account)
pub fn fbSeed(self: *Fx) !void { const aa = self.ar.allocator(); { var db = try self.dbAt(try self.at("part/fb/acct/main/stat/fb-state.db")); defer db.close(); try db.exec("CREATE TABLE ledg(id INTEGER PRIMARY KEY, lid TEXT, titl TEXT, grou TEXT, pms INTEGER, st TEXT, ums INTEGER); CREATE TABLE acts(id INTEGER PRIMARY KEY, ts INTEGER, kind TEXT, targ TEXT);");
try db.exec(try std.fmt.allocPrintSentinel(aa, "INSERT INTO ledg(lid,titl,grou,pms,st,ums) VALUES('a','A','',{d},'live',{d}),('b','B','',{d},'sold',{d}),('c','C','',{d},'live',{d}); INSERT INTO acts(ts,kind,targ) VALUES({d},'post',''),({d},'post',''),({d},'reply',''),({d},'post','');", .{ MOND + DAY, MOND + DAY, MOND + 2 * DAY, MOND + 3 * DAY, MOND - 30 * DAY, MOND - 30 * DAY, MOND + DAY, MOND + 2 * DAY, MOND + 3 * DAY, MOND - DAY }, 0)); }
{ var db = try self.dbAt(try self.at("part/fb/acct/bare/stat/fb-state.db")); defer db.close(); try db.exec("CREATE TABLE meta(k TEXT);"); } try std.Io.Dir.cwd().createDirPath(std.testing.io, try self.at("part/fb/acct/empty/stat")); }
pub fn make(self: *Fx, live: bool, week: ?wk.Week) !rr.Resu { return rr.makeRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = NOW, .week = week }); }
pub fn cntz(_: *Fx, path: [:0]const u8, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(path); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn has(_: *Fx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
