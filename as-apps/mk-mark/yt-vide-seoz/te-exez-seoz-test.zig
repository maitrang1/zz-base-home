// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built yt-vide-seoz on a scratch conf over fake sources: exit codes 0/2, JSON docs, dry-run saves nothing, live saves, list, show, lock released
// Flo: fixture + conf file > run zig-out/bin/yt-vide-seoz with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root
// Run: zig build test -Dfile=te-exez-seoz-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-seoz-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
fn confPut(f: *fx.Fx) !void { const aa = f.ar.allocator(); const tena = try std.json.Stringify.valueAlloc(aa, f.conf.data_loca_wind, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_loca_wind\":{s},\"data_loca_unix\":{s},\"part_iden\":\"" ++ fx.PART ++ "\",\"part_fold\":\"" ++ fx.FOLD ++ "\",\"utcz_mins\":0}}", .{ tena, tena }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "yt-vide-seoz.exe" else "yt-vide-seoz" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; help 0; stat; dry-run saves nothing; live saves 3; list; show; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.all(); try confPut(&f);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); try eq(@as(u8, 2), (try exec(&f, &.{"runz"})).code); try eq(@as(u8, 2), (try exec(&f, &.{ "runz", "--nich", "boat" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "list", "--nich", "cars", "--live" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "show", "--nich", "cars" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "show", "C_p1", "--nich", "cars" })).code);
const st = try exec(&f, &.{ "stat", "--nich", "cars", "--json" }); try eq(@as(u8, 0), st.code); const sj = try json(&f, st.outp); try eq(true, sj.object.get("rf_found").?.bool); try eq(true, sj.object.get("de_found").?.bool);
const dr = try exec(&f, &.{ "runz", "--nich", "cars" }); try eq(@as(u8, 0), dr.code); try tt.expect(has(dr.outp, "picks 4 | to do 4 | made 3 | skipped 1")); try eq(false, f.has(f.dirz.outz));
const lv = try exec(&f, &.{ "runz", "--nich", "cars", "--live", "--json" }); try eq(@as(u8, 0), lv.code); try eq(@as(i64, 3), (try json(&f, lv.outp)).object.get("made").?.integer); try eq(@as(i64, 3), try f.cntz(f.dirz.outz, "SELECT COUNT(*) FROM seoz;"));
const ls = try exec(&f, &.{ "list", "--nich", "cars" }); try eq(@as(u8, 0), ls.code); try tt.expect(has(ls.outp, "texts 3")); const sh = try exec(&f, &.{ "show", "C_p1", "--nich", "cars" }); try eq(@as(u8, 0), sh.code); try tt.expect(has(sh.outp, "#KiaMorning")); try tt.expect(has(sh.outp, "0:00 ")); try eq(@as(u8, 2), (try exec(&f, &.{ "show", "C_p9", "--nich", "cars" })).code);
try eq(false, f.has(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-seoz.lock" }))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
