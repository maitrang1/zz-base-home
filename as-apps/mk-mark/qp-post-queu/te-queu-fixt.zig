// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a fake de-desc-gene DB (copy_fina, metz) in a scratch folder, a test conf (cars: shor), a fake gate tool (claims, label, ask, show), and runz / mark runners
// Flo: init (flat) or initPart (partner tree for exe tests) > copyAdd / copySet > runz / mark > count on our DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files; never the real partner folder or a real gate tool
// Run: used by ru-queu-main-test.zig, te-exez-queu-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rm = @import("ru-queu-main.zig"); const call = @import("ru-tool-call.zig");
const SSCH = "CREATE TABLE copy(prod_priv TEXT NOT NULL, chan TEXT NOT NULL, prod_publ TEXT NOT NULL, stat TEXT NOT NULL, vers INTEGER NOT NULL, sorc TEXT NOT NULL, titl TEXT NOT NULL, capt TEXT NOT NULL, scri TEXT NOT NULL, time_updt INTEGER NOT NULL, PRIMARY KEY(prod_priv, chan)); CREATE VIEW copy_fina AS SELECT prod_priv, prod_publ, chan, vers, sorc, titl, capt, scri, time_updt FROM copy WHERE stat = 'curr'; CREATE TABLE metz(keyz TEXT PRIMARY KEY, valu TEXT NOT NULL); INSERT INTO metz VALUES('prof', 'cars'); PRAGMA user_version=1;";
pub const H: i64 = 3_600_000; pub const D: i64 = 86_400_000; pub const BASE: i64 = 20_000 * D + 10 * H;
// the fake tool's behavior: show answer word, and a tool that will not run
pub var answ: []const u8 = "pending"; pub var dead = false; pub var asks: usize = 0;
pub fn fake(allo: std.mem.Allocator, iozz: std.Io, argv: []const []const u8, stdn: []const u8, secs: u32, cwd: []const u8) anyerror!call.Outp { _ = iozz; _ = secs; _ = cwd; if (dead) return error.ToolFail; const cmdz = argv[1];
if (std.mem.eql(u8, cmdz, "chek")) { if (std.mem.indexOf(u8, stdn, "cam kết") != null) return .{ .code = 3, .text = "{\"hitz\":[{\"word\":\"cam kết\"}]}" }; return .{ .code = 0, .text = "{}" }; }
if (std.mem.eql(u8, cmdz, "stam")) { var aiz = false; for (argv) |one| { if (std.mem.eql(u8, one, "--ai")) aiz = true; } const text = try std.fmt.allocPrint(allo, "{s}\n\n{s}", .{ if (aiz) "BOT AI" else "BOT", stdn }); return .{ .code = 0, .text = try std.json.Stringify.valueAlloc(allo, .{ .text = text }, .{}) }; }
if (std.mem.eql(u8, cmdz, "ask")) { asks += 1; return .{ .code = 0, .text = try std.fmt.allocPrint(allo, "{{\"id\":\"ask_{d}\"}}", .{asks}) }; }
if (std.mem.eql(u8, cmdz, "show")) return .{ .code = 0, .text = try std.fmt.allocPrint(allo, "{{\"st\":\"{s}\"}}", .{answ}) }; return .{ .code = 2, .text = "" }; }
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dedb: sq.Db, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", nowz: i64 = BASE,
fn base(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); self.nowz = BASE; answ = "pending"; dead = false; asks = 0; self.conf = .{ .utcz_mins = 0, .askd_maxz = 2 }; const aa = self.ar.allocator(); var nich: cfgz.Nich = .{}; try nich.chan_list.map.put(aa, "shor", .{ .day_maxz = 2, .hour_from = 8, .hour_toto = 21, .gap_mins = 60 }); try self.conf.nich_list.map.put(aa, "cars", nich); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); }
fn dbOpen(self: *Fx) !void { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(self.dirz.copz).?); self.dedb = try sq.Db.open(self.dirz.copz); try self.dedb.exec(SSCH); }
pub fn init(self: *Fx) !void { try self.base(); const aa = self.ar.allocator(); const data = try std.fmt.allocPrint(aa, "{s}/data", .{self.root}); self.dirz = .{ .copz = try std.fmt.allocPrintSentinel(aa, "{s}/s.db", .{self.root}, 0), .data = data, .outz = try std.fmt.allocPrintSentinel(aa, "{s}/q.db", .{data}, 0) }; try self.dbOpen(); }
pub fn initPart(self: *Fx) !void { try self.base(); const aa = self.ar.allocator(); const absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); self.conf.data_loca_wind = absz; self.conf.data_loca_unix = absz; self.conf.part_iden = "pa_t1"; self.conf.part_fold = "a001/b002/c003"; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h", "cars"); try self.dbOpen(); }
pub fn deinit(self: *Fx) void { self.dedb.close(); self.tmpz.cleanup(); self.ar.deinit(); }
pub fn copyAdd(self: *Fx, priv: []const u8, publ: []const u8, chan: []const u8, vers: i64, sorc: []const u8, capt: []const u8) !void { var stm = try self.dedb.prep("INSERT INTO copy VALUES(?,?,?,'curr',?,?,'Title',?,'',?) ON CONFLICT(prod_priv, chan) DO UPDATE SET vers=excluded.vers, capt=excluded.capt, stat='curr';"); defer stm.fini(); try stm.bindText(1, priv); try stm.bindText(2, chan); try stm.bindText(3, publ); try stm.bindInt(4, vers); try stm.bindText(5, sorc); try stm.bindText(6, capt); try stm.bindInt(7, self.nowz); _ = try stm.step(); }
pub fn exec(self: *Fx, sqlz: [:0]const u8) !void { try self.dedb.exec(sqlz); }
pub fn runz(self: *Fx, live: bool) !rm.Resu { return rm.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .nich = "cars", .live = live, .nowz = self.nowz, .run = fake }); }
pub fn mark(self: *Fx, code: []const u8, toto: []const u8) !rm.Mark { return rm.markRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .nich = "cars", .live = true, .nowz = self.nowz, .run = fake }, code, "shor", toto); }
pub fn cntz(self: *Fx, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn textOf(self: *Fx, sqlz: [:0]const u8) ![]const u8 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return ""; return self.ar.allocator().dupe(u8, stm.colText(0)); }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
