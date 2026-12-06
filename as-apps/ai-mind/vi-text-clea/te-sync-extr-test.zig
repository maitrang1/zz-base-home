// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for sync with fields: cars profile fills extr, all profile does not, edits and recalls follow
// Flo: fake Zalo store > syncRun cars/all dry-run and live > read the extr table back
// I/O: scratch dir only
// Run: zig build test -Dfile=te-sync-extr-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const clea = @import("st-clea-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dicz = @import("st-teen-dict.zig"); const sync = @import("ru-sync-main.zig"); const fx = @import("te-sync-fixt.zig");
const allo = std.testing.allocator; const eq = std.testing.expectEqual;
const AD = "Toyota Camry sản xuất 2021 odo 7 vạn km chào 830tr thu 815tr"; const CLASH = "Xe 1 chào 360 thu 345 / Xe 2 chào 400 thu 380";
const Sc = struct { tmpz: std.testing.TmpDir, ar: std.heap.ArenaAllocator, rawz: [:0]const u8, outz: [:0]const u8, dict: dicz.Dict, raw: sq.Db,
fn init(self: *Sc) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(allo); const aa = self.ar.allocator(); self.rawz = try std.fmt.allocPrintSentinel(aa, ".zig-cache/tmp/{s}/raw.db", .{self.tmpz.sub_path}, 0); self.outz = try std.fmt.allocPrintSentinel(aa, ".zig-cache/tmp/{s}/out.db", .{self.tmpz.sub_path}, 0); self.dict = try dicz.dictMake(aa, &.{}, null, 100); self.raw = try fx.rawzMake(self.rawz); }
fn fini(self: *Sc) void { self.raw.close(); self.ar.deinit(); self.tmpz.cleanup(); }
fn add(self: *Sc, line: fx.Line) !void { try fx.lineAdd(&self.raw, line); }
fn go(self: *Sc, cars: bool, live: bool) !sync.Repo { return sync.syncRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .srcz = self.rawz, .outz = self.outz, .conf = .{}, .dict = &self.dict, .cars = cars, .live = live }); }
fn num(self: *Sc, sqlz: [:0]const u8) !i64 { var out = try clea.Out.openRo(self.outz); defer out.close(); var sel = try out.dbzz.prep(sqlz); defer sel.fini(); if (!try sel.step()) return -1; return sel.colInt(0); } };
fn base(sc: *Sc) !void { try sc.add(.{ .thre = "t1", .mess = "m1", .text = AD }); try sc.add(.{ .thre = "t1", .mess = "m2", .text = "chào cả nhà" }); try sc.add(.{ .thre = "t1", .mess = "m3", .text = CLASH }); }
test "cars dry-run counts fields and warnings and writes nothing; live fills extr; the all profile never does" { var sc: Sc = undefined; try sc.init(); defer sc.fini(); try base(&sc);
const dry = try sc.go(true, false); try eq(@as(u32, 2), dry.kept); try eq(@as(u32, 1), dry.skip_gate); try eq(@as(u32, 1), dry.ext); try eq(@as(u32, 1), dry.warn); _ = std.Io.Dir.cwd().statFile(std.testing.io, sc.outz, .{}) catch |err| try eq(error.FileNotFound, err);
const live = try sc.go(true, true); try eq(@as(u32, 1), live.ext); try eq(@as(i64, 2), try sc.num("SELECT COUNT(*) FROM extr;")); try eq(@as(i64, 830000000), try sc.num("SELECT pric_publ FROM extr WHERE mess_iden='m1';")); try eq(@as(i64, 815000000), try sc.num("SELECT pric_priv FROM extr WHERE mess_iden='m1';")); try eq(@as(i64, 70000), try sc.num("SELECT km FROM extr WHERE mess_iden='m1';")); try eq(@as(i64, 2021), try sc.num("SELECT year FROM extr WHERE mess_iden='m1';"));
try eq(@as(i64, 1), try sc.num("SELECT COUNT(*) FROM extr WHERE mess_iden='m3' AND pric_publ IS NULL AND pric_priv IS NULL AND warn='price_multi';")); try eq(@as(i64, 0), try sc.num("SELECT COUNT(*) FROM extr WHERE mess_iden='m2';"));
var two: Sc = undefined; try two.init(); defer two.fini(); try base(&two); const all = try two.go(false, true); try eq(@as(u32, 0), all.ext); try eq(@as(u32, 0), all.warn); try eq(@as(i64, 3), try two.num("SELECT COUNT(*) FROM clea;")); try eq(@as(i64, 0), try two.num("SELECT COUNT(*) FROM extr;")); }
test "an edit replaces the fields, also when the new text fails the gate; a recall removes the row; a rerun changes nothing" { var sc: Sc = undefined; try sc.init(); defer sc.fini(); try base(&sc); _ = try sc.go(true, true);
try sc.add(.{ .thre = "t1", .mess = "m1", .vers = "edit", .text = "Toyota Camry odo 8 vạn km giá 800 triệu" }); _ = try sc.go(true, true); try eq(@as(i64, 80000), try sc.num("SELECT km FROM extr WHERE mess_iden='m1';")); try eq(@as(i64, 800000000), try sc.num("SELECT pric_publ FROM extr WHERE mess_iden='m1';")); try eq(@as(i64, 1), try sc.num("SELECT COUNT(*) FROM extr WHERE mess_iden='m1' AND pric_priv IS NULL AND year IS NULL;"));
try sc.add(.{ .thre = "t1", .mess = "m1", .vers = "edit", .text = "ok nhé" }); const gated = try sc.go(true, true); try eq(@as(u32, 1), gated.kept); try eq(@as(u32, 0), gated.skip_gate); try eq(@as(i64, 1), try sc.num("SELECT COUNT(*) FROM extr WHERE mess_iden='m1' AND km IS NULL AND pric_publ IS NULL;"));
try sc.add(.{ .thre = "t1", .mess = "m1", .vers = "recl", .kind = "recl" }); const rec = try sc.go(true, true); try eq(@as(u32, 1), rec.recl); try eq(@as(i64, 0), try sc.num("SELECT COUNT(*) FROM extr WHERE mess_iden='m1';")); try eq(@as(i64, 1), try sc.num("SELECT COUNT(*) FROM extr WHERE mess_iden='m3';")); const again = try sc.go(true, true); try eq(@as(u32, 0), again.lines); try eq(@as(i64, 1), try sc.num("SELECT COUNT(*) FROM extr;")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
