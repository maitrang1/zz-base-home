// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for spec load: old KEYs and words mapped, top-level trim kept, bad rows counted, dry-run keeps nothing, a rerun is same, missing or bad file
// Flo: scratch JSON file > loadRun dry-run > live > live again > look at the sheets
// I/O: scratch files under .zig-cache/tmp
// Run: zig build test -Dfile=ru-spec-load-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-temp-fixt.zig"); const ld = @import("ru-spec-load.zig"); const sp = @import("st-spec-sqli.zig");
const tt = std.testing; const eq = tt.expectEqual;
const SHEE =
\\[{"brand":"Mazda","model":"CX-5","trim":"","year":2023,"spec":"{\"ORIGIN\":\"Imported\",\"SEAT_COUNT\":\"5\",\"FOO\":\"x\",\"FUEL_TYPE\":\"Coal\"}","source":"https://bonbanh.com/a"},
\\{"brand":"Mazda","model":"CX-5","trim":"2.0 Luxury","year":"2023","spec":{"gear_type":"auto"},"source":["https://a.vn/b","ftp://c"]},
\\{"brand":"Kia","model":"K3","trim":"","year":2020,"spec":{"seat_coun":"5"},"source":"none"},
\\{"brand":"Kia","model":"K3","trim":"","spec":{"seat_coun":"5"},"source":"https://a.vn"},
\\{"brand":"Kia","model":"K3","trim":"","year":2020,"spec":{"seat_coun":"99"},"source":"https://a.vn"},
\\7]
;
fn put(f: *fx.Fx, name: []const u8, data: []const u8) ![]const u8 { const path = try std.fs.path.join(f.ar.allocator(), &.{ f.root, name }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = path, .data = data }); return path; }
fn run(f: *fx.Fx, file: []const u8, live: bool) !ld.Repo { return ld.loadRun(.{ .allo = f.ar.allocator(), .iozz = tt.io, .conf = f.conf, .nich = "cars", .dirs = f.dirz, .live = live, .file = file, .now = 100 }); }
test "dry-run counts, keeps nothing; live saves; rerun is same" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); const aa = f.ar.allocator(); const file = try put(&f, "s.json", SHEE);
const dry = try run(&f, file, false); try eq(@as(u32, 6), dry.rows); try eq(@as(u32, 2), dry.new); try eq(@as(u32, 4), dry.bad); try eq(@as(u32, 2), dry.fild_bad); try eq(@as(u32, 1), dry.fild_unkn); try eq(@as(usize, 4), dry.bad_list.len); try tt.expect(!f.has(f.dirz.outz));
const live = try run(&f, file, true); try eq(@as(u32, 2), live.new); try eq(@as(u32, 2), (try run(&f, file, true)).same);
var out = try sp.work(aa, tt.io, f.dirz.data, f.dirz.outz, false); defer out.close(); const base = (try sp.specGet(&out, aa, "mazda|cx5|base|2023")).?; try tt.expectEqualStrings("https://bonbanh.com/a", base.sorc); try eq(@as(usize, 2), base.valu.len);
var seen: usize = 0; for (base.valu) |one| { if (std.mem.eql(u8, one.name, "orig_type")) { try tt.expectEqualStrings("impo", one.valu); seen += 1; } if (std.mem.eql(u8, one.name, "seat_coun")) { try tt.expectEqualStrings("5", one.valu); seen += 1; } } try eq(@as(usize, 2), seen);
const lux = (try sp.specGet(&out, aa, "mazda|cx5|20luxury|2023")).?; try tt.expectEqualStrings("https://a.vn/b", lux.sorc); try eq(@as(usize, 2), lux.valu.len); out.rollback(); }
test "a sheet that holds only a trim name is no sheet" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); const file = try put(&f, "t.json", "[{\"brand\":\"Kia\",\"model\":\"K3\",\"trim\":\"base\",\"year\":2020,\"spec\":{},\"source\":\"https://a.vn\"}]"); const repo = try run(&f, file, true); try eq(@as(u32, 0), repo.new); try eq(@as(u32, 1), repo.bad); }
test "no file, not an array, not JSON" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try tt.expectError(error.NoFile, run(&f, try std.fs.path.join(f.ar.allocator(), &.{ f.root, "none.json" }), false)); try tt.expectError(error.BadSpec, run(&f, try put(&f, "o.json", "{}"), false)); try tt.expectError(error.BadSpec, run(&f, try put(&f, "x.json", "[{"), false)); try eq(@as(u32, 0), (try run(&f, try put(&f, "b.json", "\xEF\xBB\xBF[]"), false)).rows); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
