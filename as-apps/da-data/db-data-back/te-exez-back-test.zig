// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built db-data-back on a scratch conf over a scratch tree: exit codes 0/2/4, JSON docs, dry-run writes nothing, live copies, list, lock released, trash missing = 4
// Flo: fixture + conf file > run zig-out/bin/db-data-back with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root or trash
// Run: zig build test -Dfile=te-exez-back-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-back-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
fn confPut(f: *fx.Fx, trsh: []const u8) !void { const aa = f.ar.allocator(); const qt = struct { fn q(allo: std.mem.Allocator, text: []const u8) ![]const u8 { return std.json.Stringify.valueAlloc(allo, text, .{}); } }; const data = try qt.q(aa, f.dirz.data); const tena = try qt.q(aa, f.dirz.tena); const back = try qt.q(aa, f.dirz.back); const trs2 = try qt.q(aa, trsh);
const text = try std.fmt.allocPrint(aa, "{{\"data_dirz_wind\":{s},\"data_dirz_unix\":{s},\"tena_root_wind\":{s},\"tena_root_unix\":{s},\"back_dirz_wind\":{s},\"back_dirz_unix\":{s},\"trsh_dirz_wind\":{s},\"trsh_dirz_unix\":{s}}}", .{ data, data, tena, tena, back, back, trs2, trs2 }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "db-data-back.exe" else "db-data-back" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; help 0; stat; dry-run writes nothing; live copies 2; same day skips; list; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.tree(); try confPut(&f, f.dirz.trsh);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); for ([_][]const []const u8{ &.{ "list", "--live" }, &.{ "stat", "--max", "3" }, &.{ "runz", "--fail" }, &.{"zzzz"} }) |argv| try eq(@as(u8, 2), (try exec(&f, argv)).code);
const stat = try exec(&f, &.{"stat"}); try eq(@as(u8, 0), stat.code); try tt.expect(has(stat.outp, "sets 0 (keep 7)")); const dry = try exec(&f, &.{ "runz", "--json" }); try eq(@as(u8, 0), dry.code); const dj = try json(&f, dry.outp); try tt.expect(dj.object.get("dry_run").?.bool); try eq(@as(i64, 2), dj.object.get("foun").?.integer); try tt.expect(!f.has("part/own/back"));
const live = try exec(&f, &.{ "runz", "--live" }); try eq(@as(u8, 0), live.code); try tt.expect(has(live.outp, "| DBs 2 | copied 2, failed 0, skipped 0")); try tt.expect(f.has("part/own/back")); try tt.expect(!f.has("part/own/run-back.lock")); const agn = try exec(&f, &.{ "runz", "--live" }); try tt.expect(has(agn.outp, "copied 0, failed 0, skipped 2"));
const list = try exec(&f, &.{ "list", "--max", "1", "--json" }); try eq(@as(u8, 0), list.code); try eq(@as(usize, 1), (try json(&f, list.outp)).object.get("rows").?.array.items.len); try tt.expect(has((try exec(&f, &.{"stat"})).outp, "sets 1 (keep 7)")); }
test "trash folder missing = 4 (no_trash), nothing written" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.tree(); try confPut(&f, try f.at("nope/zz-dele-auto")); const resu = try exec(&f, &.{ "runz", "--live", "--json" }); try eq(@as(u8, 4), resu.code); try tt.expectEqualStrings("no_trash", (try json(&f, resu.outp)).object.get("code").?.string); try tt.expect(!f.has("part/own/back")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
