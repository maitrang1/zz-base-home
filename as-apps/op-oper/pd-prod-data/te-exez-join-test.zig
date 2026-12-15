// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built pd-prod-data on a scratch conf over fake sources: exit codes, JSON docs, dry-run saves nothing, live, list, --pool, lock released
// Flo: fixture + conf file > run zig-out/bin/pd-prod-data with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root
// Run: zig build test -Dfile=te-exez-join-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-join-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
fn confPut(f: *fx.Fx) !void { const aa = f.ar.allocator(); const text = try std.json.Stringify.valueAlloc(aa, f.conf, .{}); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "pd-prod-data.exe" else "pd-prod-data" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; stat; dry-run saves nothing; live; list shows public data only; --pool; missing car DB = 4; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); try confPut(&f);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); try eq(@as(u8, 2), (try exec(&f, &.{"runz"})).code); try eq(@as(u8, 2), (try exec(&f, &.{ "runz", "--nich", "boat" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "list", "--nich", "cars", "--live" })).code);
const st = try exec(&f, &.{ "stat", "--nich", "cars", "--json" }); try eq(@as(u8, 0), st.code); try eq(@as(usize, 6), (try json(&f, st.outp)).object.get("found").?.array.items.len);
const dr = try exec(&f, &.{ "runz", "--nich", "cars" }); try eq(@as(u8, 0), dr.code); try tt.expect(has(dr.outp, "dry-run (nothing saved)")); try tt.expect(has(dr.outp, "cars 3 | for sale 2 | media 3 (2 on disk)")); try eq(false, f.has(f.dirz.outz));
const lv = try exec(&f, &.{ "runz", "--nich", "cars", "--live", "--json" }); try eq(@as(u8, 0), lv.code); try eq(@as(i64, 3), (try json(&f, lv.outp)).object.get("cars").?.integer);
const ls = try exec(&f, &.{ "list", "--nich", "cars" }); try eq(@as(u8, 0), ls.code); try tt.expect(has(ls.outp, "for sale 2 | showing 2")); try tt.expect(has(ls.outp, "1 | C_2 | kia ray 2021 | 250")); try tt.expect(has((try exec(&f, &.{ "list", "--nich", "cars", "--max", "1" })).outp, "for sale 2 | showing 1")); try tt.expect(!has(ls.outp, "Secret")); try eq(false, f.has(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-join.lock" })));
try tt.expect(has(ls.outp, "| ready 1")); try tt.expect(has(ls.outp, "1 | C_2 | kia ray 2021 | 250 |  | not ready: photos 1, year")); try tt.expect(has(ls.outp, "| Kia Morning | ready\n") or has(ls.outp, "| Kia Morning | ready")); const rd = try exec(&f, &.{ "list", "--nich", "cars", "--redy" }); try eq(@as(u8, 0), rd.code); try tt.expect(has(rd.outp, "for sale 2 | showing 1 (best rank first, ready only) | ready 1")); try tt.expect(has(rd.outp, "C_1")); try tt.expect(!has(rd.outp, "C_2")); const rj2 = try exec(&f, &.{ "list", "--nich", "cars", "--redy", "--json" }); try eq(@as(u8, 0), rj2.code); try tt.expect(has(rj2.outp, "\"redy\":true"));
try eq(@as(u8, 2), (try exec(&f, &.{ "runz", "--nich", "cars", "--redy" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "stat", "--redy" })).code);
try f.sql(f.dirz.outz, "DROP VIEW sale_fina; CREATE VIEW sale_fina AS SELECT prod_publ, bran, modl, year, pric_publ, rank, scor, titl, capt FROM prod_full WHERE stat IN ('live','redy') ORDER BY rank;"); const od = try exec(&f, &.{ "list", "--nich", "cars" }); try eq(@as(u8, 0), od.code); try tt.expect(has(od.outp, "| ready unknown")); try tt.expect(has(od.outp, "| ready 0")); const odr = try exec(&f, &.{ "list", "--nich", "cars", "--redy" }); try eq(@as(u8, 0), odr.code); try tt.expect(has(odr.outp, "showing 0"));
try eq(@as(u8, 4), (try exec(&f, &.{ "runz", "--nich", "cars", "--pool", "pa_none:a000/b000/c000" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "stat", "--pool", "bad" })).code); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
