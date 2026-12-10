// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with a fake qp-post-queu DB (view slot_fina), a fake pm-prod-mast DB (prod + medi) with real JPEG / JPEG XL photo files, and a fake tool runner that records every call
// Flo: init > seed > run (dry, live) with the fake tool > counts on the ledger DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite + photo files; never the real data root, never a real tool
// Run: used by ru-send-main-test.zig, te-exez-send-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rs = @import("ru-send-main.zig"); const tool = @import("ru-tool-call.zig");
pub const PART = "pa_test01"; pub const FOLD = "a000/b000/c000"; pub const NOW: i64 = 1_796_817_600_000; pub const DAY: i64 = 86_400_000;
pub const JPEG = "\xFF\xD8\xFF\xE0fakejpeg"; pub const JXLZ = "\xFF\x0Afakejxl";
// the fake tool: post_code / mark_code = exit codes, post_err = the post never finishes; posts / marks = calls seen, last = the last post argv joined by '|'
pub const Fake = struct { post_code: u8 = 0, mark_code: u8 = 0, post_err: bool = false, posts: usize = 0, marks: usize = 0, lives: usize = 0, live_code: u8 = 0, last: [4096]u8 = undefined, lenz: usize = 0, mark_last: [512]u8 = undefined, mlen: usize = 0 };
pub var fake: Fake = .{};
fn keep(buf: []u8, argv: []const []const u8) usize { var at: usize = 0; for (argv) |one| { if (at + one.len + 1 > buf.len) break; @memcpy(buf[at .. at + one.len], one); at += one.len; buf[at] = '|'; at += 1; } return at; }
pub fn fakeTool(_: std.mem.Allocator, _: std.Io, argv: []const []const u8, _: []const u8, _: u32, _: []const u8) anyerror!tool.Outp { if (std.mem.eql(u8, argv[1], "mark") and argv.len > 3 and std.mem.eql(u8, argv[3], "live")) { fake.lives += 1; return .{ .code = fake.live_code, .text = "" }; } if (std.mem.eql(u8, argv[1], "mark")) { fake.marks += 1; fake.mlen = keep(&fake.mark_last, argv); return .{ .code = fake.mark_code, .text = "" }; } fake.posts += 1; fake.lenz = keep(&fake.last, argv); if (fake.post_err) return error.ToolFail; return .{ .code = fake.post_code, .text = "" }; }
pub fn lastPost() []const u8 { return fake.last[0..fake.lenz]; }
pub fn lastMark() []const u8 { return fake.mark_last[0..fake.mlen]; }
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", absz: []const u8 = "",
pub fn init(self: *Fx) !void { fake = .{}; self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); self.absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const tena = try self.at("part"); const miss = try self.at("no-tool");
self.conf = .{ .data_loca_wind = tena, .data_loca_unix = tena, .part_iden = PART, .part_fold = FOLD, .fbzz_exez_wind = miss, .fbzz_exez_unix = miss, .qpzz_exez_wind = miss, .qpzz_exez_unix = miss, .utcz_mins = 0 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h", "cars"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
pub fn at(self: *Fx, rela: []const u8) ![]const u8 { const aa = self.ar.allocator(); var part: std.ArrayList([]const u8) = .empty; try part.append(aa, self.absz); var iter = std.mem.splitScalar(u8, rela, '/'); while (iter.next()) |one| try part.append(aa, one); return std.fs.path.join(aa, part.items); }
fn dbAt(self: *Fx, path: []const u8) !sq.Db { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); return sq.Db.open(try self.ar.allocator().dupeSentinel(u8, path, 0)); }
fn photo(self: *Fx, rela: []const u8, byte: []const u8) !void { const aa = self.ar.allocator(); var part: std.ArrayList([]const u8) = .empty; try part.append(aa, self.dirz.pmdr); var iter = std.mem.splitScalar(u8, rela, '/'); while (iter.next()) |one| try part.append(aa, one); const path = try std.fs.path.join(aa, part.items); try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = byte }); }
// qp: p1 + p6 shor ready, p2 JPEG XL only, p3 zlgr (no adapter), p5 sold, p4 not due yet
pub fn qpSeed(self: *Fx) !void { var db = try self.dbAt(self.dirz.qpdb); defer db.close(); const aa = self.ar.allocator(); try db.exec("CREATE TABLE item(prod_priv TEXT, prod_publ TEXT, chan TEXT, vers INTEGER, titl TEXT, fina TEXT, scri TEXT, ap_iden TEXT, slot INTEGER); CREATE VIEW slot_fina AS SELECT prod_priv, prod_publ, chan, vers, titl, fina, scri, ap_iden, slot FROM item;");
const rows = [_]struct { []const u8, []const u8, i64 }{ .{ "p1", "shor", NOW - 1000 }, .{ "p2", "shor", NOW - 900 }, .{ "p3", "zlgr", NOW - 800 }, .{ "p4", "shor", NOW + DAY }, .{ "p5", "shor", NOW - 700 }, .{ "p6", "shor", NOW - 600 } }; for (rows) |one| try db.exec(try std.fmt.allocPrintSentinel(aa, "INSERT INTO item VALUES('{s}','C_{s}','{s}',1,'Car {s}','Text {s} [AI]','','',{d});", .{ one[0], one[0], one[1], one[0], one[0], one[2] }, 0)); }
// move every slot by delta ms (the real exe reads the real clock)
pub fn qpShift(self: *Fx, delta: i64) !void { var db = try self.dbAt(self.dirz.qpdb); defer db.close(); try db.exec(try std.fmt.allocPrintSentinel(self.ar.allocator(), "UPDATE item SET slot = slot + ({d});", .{delta}, 0)); }
pub fn pmSeed(self: *Fx) !void { { var db = try self.dbAt(self.dirz.pmdb); defer db.close(); try db.exec("CREATE TABLE prod(prod_priv TEXT, stat TEXT, pric_publ INTEGER); CREATE TABLE medi(prod_priv TEXT, hash TEXT, file TEXT, byte INTEGER, bund_iden TEXT, time_sent INTEGER, time_made INTEGER); INSERT INTO prod VALUES('p1','live',500),('p2','redy',300),('p3','redy',100),('p5','sold',900),('p6','redy',700); INSERT INTO medi VALUES('p1','a','cars/01/a.jxl',1,'',1,1),('p1','b','cars/01/b.jxl',1,'',2,1),('p2','c','cars/02/c.jxl',1,'',1,1),('p5','d','cars/05/d.jxl',1,'',1,1),('p6','e','cars/06/e.jxl',1,'',1,1);"); }
try self.photo("cars/01/a.jxl", JXLZ); try self.photo("cars/01/b.jxl", JPEG); try self.photo("cars/02/c.jxl", JXLZ); try self.photo("cars/05/d.jxl", JPEG); try self.photo("cars/06/e.jxl", JPEG); }
pub fn run(self: *Fx, live: bool, maxz: u32) !rs.Resu { return rs.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .nich = "cars", .live = live, .nowz = NOW, .maxz = maxz, .tool = fakeTool }); }
pub fn settle(self: *Fx, live: bool, code: []const u8, stat: []const u8) !rs.Plan { return rs.settleRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .nich = "cars", .live = live, .nowz = NOW, .maxz = 1, .tool = fakeTool }, code, "shor", stat); }
pub fn cntz(_: *Fx, path: [:0]const u8, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(path); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn has(_: *Fx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
