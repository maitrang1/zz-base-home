// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built pp-prod-part on a scratch conf over fake sources: exit codes, JSON docs, dry-run saves nothing, live saves, list, show, chek, lock released
// Flo: fixture > run zig-out/bin/pp-prod-part with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root
// Run: zig build test -Dfile=te-exez-part-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-part-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "pp-prod-part.exe" else "pp-prod-part" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try f.confPath()); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
test "usage and help" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); try eq(@as(u8, 2), (try exec(&f, &.{"runz"})).code); try eq(@as(u8, 2), (try exec(&f, &.{ "runz", "--nich", "boat" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "list", "--nich", "cars" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "show", "--nich", "cars" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "stat", "--part", "pa_x" })).code); try eq(@as(u8, 4), (try exec(&f, &.{ "runz", "--nich", "cars" })).code); }
test "dry-run saves nothing; live saves; list, show, chek; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed();
try eq(@as(u8, 3), (try exec(&f, &.{ "chek", "--nich", "cars" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "list", "--nich", "cars", "--cate", "brand" })).code);
const dr = try exec(&f, &.{ "runz", "--nich", "cars" }); try eq(@as(u8, 0), dr.code); try tt.expect(has(dr.outp, "products 3 | memberships 13")); try tt.expect(has(dr.outp, "group: Cho Xe 2")); try eq(false, f.has(f.dirz.outz));
const lv = try exec(&f, &.{ "runz", "--nich", "cars", "--live", "--json" }); try eq(@as(u8, 0), lv.code); try tt.expect(has(lv.outp, "\"memb\":13"));
const vals = try exec(&f, &.{ "list", "--nich", "cars", "--cate", "group" }); try eq(@as(u8, 0), vals.code); try tt.expect(has(vals.outp, "Cho Xe | 2")); const one = try exec(&f, &.{ "list", "--nich", "cars", "--cate", "group=cho xe" }); try tt.expect(has(one.outp, "products 2") and has(one.outp, "cars_AAAA_AAAA | pr_p1")); try eq(@as(u8, 2), (try exec(&f, &.{ "list", "--nich", "cars", "--cate", "nope" })).code);
const sh = try exec(&f, &.{ "show", "cars aaaa aaaa", "--nich", "cars" }); try eq(@as(u8, 0), sh.code); try tt.expect(has(sh.outp, "cars_AAAA_AAAA | pr_p1") and has(sh.outp, "body: suv")); try eq(@as(u8, 2), (try exec(&f, &.{ "show", "cars_ZZZZ_ZZZZ", "--nich", "cars" })).code);
try eq(@as(u8, 0), (try exec(&f, &.{ "chek", "--nich", "cars" })).code); try f.exec(f.dirz.pmdb, "UPDATE prod_fina SET stat='gone' WHERE prod_priv='pr_p1';"); try eq(@as(u8, 0), (try exec(&f, &.{ "chek", "--nich", "cars" })).code); try f.exec(f.dirz.pmdb, "UPDATE prod_fina SET bran='mazda' WHERE prod_priv='pr_p1';"); const ck = try exec(&f, &.{ "chek", "--nich", "cars" }); try eq(@as(u8, 3), ck.code); try tt.expect(has(ck.outp, "missing 1 | stale 1"));
const stt = try exec(&f, &.{ "stat", "--nich", "cars", "--json" }); try eq(@as(u8, 0), stt.code); try tt.expect(has(stt.outp, "\"built\":true")); try eq(false, f.has(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-part.lock" }))); }
test "another partner: own categories, same pool, own DB; no file = nothing" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.seed(); const aa = f.ar.allocator();
const base = [_][]const u8{ "--nich", "cars", "--part", "pa_two", "--fold", "a000/b000/c001" }; const dirz = try std.fs.path.join(aa, &.{ f.tena, "pn-part-data", "a000", "b000", "c001", "pa_two", "APPs-zzOWN.com", "op-oper", "pp-prod-part" }); const conf = try std.fs.path.join(aa, &.{ dirz, "aa-conf-main.json" }); const outz = try std.fs.path.join(aa, &.{ dirz, "data", "pp-prod-part-cars.db" });
try eq(@as(u8, 2), (try exec(&f, &([_][]const u8{ "runz", "--live" } ++ base))).code); try eq(false, f.has(outz)); try std.Io.Dir.cwd().createDirPath(tt.io, dirz);
try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = conf, .data = "{\"pool_iden\":\"pa_x\"}" }); try eq(@as(u8, 2), (try exec(&f, &([_][]const u8{"runz"} ++ base))).code);
try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = conf, .data = "{\"nich_list\":{\"cars\":{\"cate_list\":{\"brand\":{\"from\":\"bran\"},\"seller\":{\"from\":\"seller\"}}}}}" });
const lv = try exec(&f, &([_][]const u8{ "runz", "--live" } ++ base)); try eq(@as(u8, 0), lv.code); try tt.expect(has(lv.outp, "products 3 | memberships 6")); try tt.expect(!has(lv.outp, "group:")); try eq(true, f.has(outz)); try eq(false, f.has(f.dirz.outz));
try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = conf, .data = "{\"nich_list\":{\"cars\":{\"cate_list\":{\"brand\":{\"from\":\"bran\"}}}}}" });
const sh = try exec(&f, &([_][]const u8{ "show", "cars_AAAA_AAAA" } ++ base)); try eq(@as(u8, 0), sh.code); try tt.expect(has(sh.outp, "brand: kia") and !has(sh.outp, "seller")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
