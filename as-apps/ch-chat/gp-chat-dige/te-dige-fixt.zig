// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with one partner, a fake za-zalo-mess store (busy group, quiet group, 1-1 chat, a message the day before), a fake AI tool, runz runner, DB readers
// Flo: init > storePut > runz (dry, live) > cntz / textOf on the digest DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files; never the real store
// Run: used by ru-dige-main-test.zig, te-exez-dige-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rm = @import("ru-dige-main.zig"); const dz = @import("ru-dige-days.zig"); const call = @import("ru-tool-call.zig");
pub const DAY = "2026-12-08"; pub const PART = "pa_test01"; pub const FOLD = "a001/b002/c003"; pub const H: i64 = 3_600_000;
pub const ANSW = "Here you go:\n{\"topics\":[\"xe Vios\",\"giá xe\"],\"decisions\":[],\"questions\":[\"ai có xe Vios?\"],\"extra\":1}\n";
// the fake AI tool: mode okay = good JSON, exit = exit 1, junk = no JSON, dead = did not run
pub var mode: enum { okay, exit, junk, dead } = .okay; pub var runs: usize = 0; pub var last: []const u8 = "";
pub fn fake(allo: std.mem.Allocator, iozz: std.Io, argv: []const []const u8, stdn: []const u8, secs: u32, cwd: []const u8) anyerror!call.Outp { _ = iozz; _ = argv; _ = secs; _ = cwd; runs += 1; last = try allo.dupe(u8, stdn); return switch (mode) { .okay => .{ .code = 0, .text = ANSW }, .exit => .{ .code = 1, .text = "" }, .junk => .{ .code = 0, .text = "sorry, no idea" }, .dead => error.ToolFail }; }
pub const THRE = "CREATE TABLE thre(acct TEXT NOT NULL, iden TEXT NOT NULL, name TEXT NOT NULL, grpz INTEGER NOT NULL, numm INTEGER NOT NULL, tsms INTEGER NOT NULL, PRIMARY KEY(acct, iden)) WITHOUT ROWID;";
pub const MESS = "CREATE TABLE mess(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, from_iden TEXT NOT NULL, from_name TEXT NOT NULL, time_sent INTEGER NOT NULL, time_capt INTEGER NOT NULL, kind TEXT NOT NULL, text TEXT NOT NULL, quot TEXT NOT NULL, vers TEXT NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden)) WITHOUT ROWID;";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", data: []const u8 = "", from: i64 = 0, seqn: usize = 0,
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); mode = .okay; runs = 0; last = ""; self.seqn = 0; const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); self.data = try std.fs.path.join(aa, &.{ absz, "root" });
self.conf = .{ .data_loca_wind = self.data, .data_loca_unix = self.data, .part_iden = PART, .part_fold = FOLD, .utcz_mins = 420, .busy_minz = 20 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h"); self.from = dz.window(dz.dayParse(DAY).?, 420).from; }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
fn mess(self: *Fx, db: *sq.Db, thre: []const u8, from: []const u8, name: []const u8, mill: i64, kind: []const u8, text: []const u8) !void { self.seqn += 1; var stm = try db.prep("INSERT INTO mess VALUES('a001',?1,?2,?3,?4,?5,?5,?6,?7,'','');"); defer stm.fini(); try stm.bindText(1, thre); try stm.bindText(2, try std.fmt.allocPrint(self.ar.allocator(), "m{d}", .{self.seqn})); try stm.bindText(3, from); try stm.bindText(4, name); try stm.bindInt(5, mill); try stm.bindText(6, kind); try stm.bindText(7, text); _ = try stm.step(); }
// g1 busy (20 photos by Ánh at 09h, 6 texts by Bình at 15h, 1 the day before); g2 quiet (3 texts); d1 = a 1-1 chat (2 texts); verz = user_version
pub fn storePut(self: *Fx, verz: u8) !void { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(self.dirz.mess).?); var db = try sq.Db.open(self.dirz.mess); defer db.close(); try db.exec(THRE); try db.exec(MESS); try db.exec("INSERT INTO thre VALUES('a001','g1','Group One',1,0,0),('a001','g2','Group Two',1,0,0),('a001','d1','Mai',0,0,0);"); const f0 = self.from;
for (0..20) |ix| try self.mess(&db, "g1", "u1", "Ánh", f0 + 9 * H + @as(i64, @intCast(ix)) * 1000, "photo", "");
for ([_][]const u8{ "Xe này giá bao nhiêu? 0912 345 678", "Xe này giá bao nhiêu? 0912 345 678", "XE đẹp ĐỜI 2020 zin", "lh 0987654321 nhé", "chào cả nhà\nai có xe Vios không?", "giá 650 triệu" }, 0..) |text, ix| try self.mess(&db, "g1", "u2", "Bình", f0 + 15 * H + @as(i64, @intCast(ix)) * 1000, "text", text);
try self.mess(&db, "g1", "u2", "Bình", f0 - 1000, "text", "hôm qua rồi"); for (0..3) |ix| try self.mess(&db, "g2", "u3", "Cường", f0 + 20 * H + @as(i64, @intCast(ix)), "text", "ok xe"); for (0..2) |ix| try self.mess(&db, "d1", "u4", "Mai", f0 + 10 * H + @as(i64, @intCast(ix)), "text", "riêng tư"); try db.exec(try std.fmt.allocPrintSentinel(self.ar.allocator(), "PRAGMA user_version={d};", .{verz}, 0)); }
pub fn runz(self: *Fx, live: bool) !rm.Resu { return rm.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = self.from + 30 * H, .day = dz.dayParse(DAY).?, .tool = fake }); }
pub fn cntz(self: *Fx, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn cntzExec(self: *Fx, sqlz: [:0]const u8) !void { var db = try sq.Db.open(self.dirz.outz); defer db.close(); try db.exec(sqlz); }
pub fn textOf(self: *Fx, sqlz: [:0]const u8) ![]const u8 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return ""; return self.ar.allocator().dupe(u8, stm.colText(0)); }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
