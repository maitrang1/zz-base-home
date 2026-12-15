// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Join tests: everything is copied, the sale view stays public, media points at real files, failures keep the last good copy
// Flo: fixture sources > dry-run > live > change / remove / break a source > read back
// I/O: scratch folder only
// Run: zig build test -Dfile=ru-join-main-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-join-fixt.zig"); const rj = @import("ru-join-main.zig"); const sqli = @import("st-stor-sqli.zig");
const tt = std.testing; const eqs = tt.expectEqualStrings; const eq = tt.expectEqual;
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
test "dry-run counts and writes nothing; live holds every table, one full row per car, a public sale view, media files" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed();
const dry = try f.run(false); try eq(@as(i64, 3), dry.cars); try eq(@as(i64, 2), dry.sale); try eq(false, f.has(f.dirz.outz)); try eq(false, f.has(f.dirz.data));
const res = try f.run(true); try eq(@as(i64, 3), res.cars); try eq(@as(i64, 2), res.sale); try eq(@as(i64, 3), res.medi); try eq(@as(i64, 2), res.here); try eq(@as(usize, 0), res.skip.len);
try eqs("desc_copy_fina;desc_form;mb_medi;pm_medi;pm_prod;prod_full;prod_medi;pt_spec;rank_rank_fina;zalo_mess;zalo_thre", try f.read("SELECT name FROM sqlite_master WHERE type='table' AND name<>'metz' ORDER BY name;"));
try eqs("Secret chat", try f.read("SELECT body FROM zalo_mess;")); try eqs("Secret Group", try f.read("SELECT name FROM zalo_thre;"));
try eqs("Secret Seller;Secret Two;Secret Three", try f.read("SELECT from_name FROM full_fina ORDER BY prod_publ;")); try eqs("C_2;C_1", try f.read("SELECT prod_publ FROM sale_fina;"));
const cols = try f.read("SELECT name FROM pragma_table_info('sale_fina');"); try eqs("prod_publ;stat;bran;modl;trim;engn;year;kmzz;pric_publ;rank;scor;titl;capt;redy;miss", cols); try tt.expect(!has(try f.read("SELECT prod_publ||'|'||COALESCE(titl,'')||'|'||COALESCE(capt,'') FROM sale_fina;"), "Secret"));
try eqs("Kia Morning", try f.read("SELECT titl FROM sale_fina WHERE prod_publ='C_1';")); try eqs("-", try f.read("SELECT titl FROM full_fina WHERE prod_publ='C_2';"));
try eqs("1;0;1", try f.read("SELECT here FROM medi_fina;")); const paths = try f.read("SELECT path FROM medi_fina;"); try tt.expect(has(paths, "/op-oper/mb-medi-bund/data/cars/h1/h1.jpg") or has(paths, "data/cars/h1/h1.jpg")); try tt.expect(!has(paths, "h2.jpg")); }
test "the rank ready flag reaches full_fina and sale_fina; an older rank DB or none leaves it empty" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); _ = try f.run(true);
try eqs("0;1", try f.read("SELECT redy FROM sale_fina;")); try eqs("photos 1, year;", try f.read("SELECT miss FROM sale_fina;")); try eqs("1;0;-", try f.read("SELECT redy FROM full_fina ORDER BY prod_publ;"));
var old: fx.Fx = undefined; try old.init(); defer old.deinit(); try old.seed(); try old.sql(try old.pathOf("rank"), fx.RANK_OLD); _ = try old.run(true); try eqs("1;2", try old.read("SELECT rank FROM sale_fina;")); try eqs("-;-", try old.read("SELECT redy FROM sale_fina;")); try eqs("-;-", try old.read("SELECT miss FROM sale_fina WHERE rank>0;"));
var non: fx.Fx = undefined; try non.init(); defer non.deinit(); try non.seed(); const cwd = std.Io.Dir.cwd(); const rank = try non.pathOf("rank"); try cwd.rename(rank, cwd, try std.fmt.allocPrint(non.ar.allocator(), "{s}.away", .{rank}), tt.io); _ = try non.run(true); try eqs("-;-", try non.read("SELECT redy FROM sale_fina;")); }
test "unchanged sources are skipped; a source change rebuilds; sources are never written" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); _ = try f.run(true);
const pm = try f.pathOf("pm"); const before = try std.Io.Dir.cwd().readFileAlloc(tt.io, pm, f.ar.allocator(), .limited(1 << 22)); const two = try f.run(true); try eq(true, two.same); try eq(@as(i64, 3), two.cars); try eq(@as(i64, 2), two.here);
const after = try std.Io.Dir.cwd().readFileAlloc(tt.io, pm, f.ar.allocator(), .limited(1 << 22)); try tt.expectEqualSlices(u8, before, after);
try f.sql(pm, "UPDATE prod SET stat='live' WHERE prod_priv='p3';"); const three = try f.run(true); try eq(false, three.same); try eq(@as(i64, 3), three.sale); try eqs("C_2;C_1;C_3", try f.read("SELECT prod_publ FROM sale_fina;")); }
test "a missing optional source leaves its cells empty; a missing car DB keeps the last copy" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); _ = try f.run(true);
const cwd = std.Io.Dir.cwd(); const rank = try f.pathOf("rank"); try cwd.rename(rank, cwd, try std.fmt.allocPrint(f.ar.allocator(), "{s}.away", .{rank}), tt.io); const res = try f.run(true); try eq(@as(usize, 1), res.skip.len); try eqs("rank", res.skip[0]); try eqs("-;-;-", try f.read("SELECT rank FROM full_fina;")); try eqs("C_1;C_2", try f.read("SELECT prod_publ FROM sale_fina;"));
const pm = try f.pathOf("pm"); try cwd.rename(pm, cwd, try std.fmt.allocPrint(f.ar.allocator(), "{s}.away", .{pm}), tt.io); try tt.expectError(error.NoSorc, f.run(true)); try eqs("3", try f.read("SELECT COUNT(*) FROM full_fina;")); }
test "a broken source rolls back; a foreign output file is left alone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); _ = try f.run(true);
try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try f.pathOf("desc"), .data = "this is not a database, just text that is long enough to be read as a header by sqlite ............................" }); try tt.expect(std.meta.isError(f.run(true))); try eqs("Kia Morning", try f.read("SELECT titl FROM sale_fina WHERE prod_publ='C_1';"));
var g: fx.Fx = undefined; try g.init(); defer g.deinit(); try g.seed(); try g.sql(g.dirz.outz, "PRAGMA journal_mode=DELETE; CREATE TABLE mine(x); INSERT INTO mine VALUES(1);"); const mine = try std.Io.Dir.cwd().readFileAlloc(tt.io, g.dirz.outz, g.ar.allocator(), .limited(1 << 22)); try tt.expectError(error.OutSchema, g.run(true)); try tt.expectEqualSlices(u8, mine, try std.Io.Dir.cwd().readFileAlloc(tt.io, g.dirz.outz, g.ar.allocator(), .limited(1 << 22))); try eqs("1", try g.read("SELECT x FROM mine;")); }
test "the read-only URI escapes what SQLite would read as options" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try eqs("file:E:/a b/%23x%3fy%25.db?mode=ro", try rj.uriRo(ar.allocator(), "E:\\a b\\#x?y%.db")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
