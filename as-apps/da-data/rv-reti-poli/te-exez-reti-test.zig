// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built rv-reti-poli on a scratch conf (one rule over a scratch tree): exit codes 0/2/4, JSON docs, dry-run moves nothing, live moves, list, lock released, trash missing = 4
// Flo: fixture + conf file > run zig-out/bin/rv-reti-poli with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root or trash
// Run: zig build test -Dfile=te-exez-reti-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-reti-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
// days = 1 and the real clock: every fixture file (dated before NOW) is old
fn confPut(f: *fx.Fx, trsh: []const u8) !void { const aa = f.ar.allocator(); const qt = struct { fn q(allo: std.mem.Allocator, text: []const u8) ![]const u8 { return std.json.Stringify.valueAlloc(allo, text, .{}); } }; const data = try qt.q(aa, f.dirz.data); const tena = try qt.q(aa, f.dirz.tena); const trs2 = try qt.q(aa, trsh); const text = try std.fmt.allocPrint(aa, "{{\"data_dirz_wind\":{s},\"data_dirz_unix\":{s},\"tena_root_wind\":{s},\"tena_root_unix\":{s},\"trsh_dirz_wind\":{s},\"trsh_dirz_unix\":{s},\"rule_list\":{{\"logs\":{{\"fold\":\"logs/a\",\"days\":1}}}}}}", .{ data, data, tena, tena, trs2, trs2 }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "rv-reti-poli.exe" else "rv-reti-poli" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; help 0; stat; dry-run moves nothing; live moves 4 (the clock is real: new.log is old too); list; lock gone; unknown rule 2" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.tree(); try confPut(&f, f.dirz.trsh);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); for ([_][]const []const u8{ &.{ "list", "--live" }, &.{ "stat", "--max", "3" }, &.{ "stat", "--rule", "logs" }, &.{"zzzz"}, &.{ "runz", "--rule", "nope" } }) |argv| try eq(@as(u8, 2), (try exec(&f, argv)).code);
const stat = try exec(&f, &.{"stat"}); try eq(@as(u8, 0), stat.code); try tt.expect(has(stat.outp, "rules 1")); try tt.expect(has(stat.outp, "rule logs |")); const dry = try exec(&f, &.{ "runz", "--json" }); try eq(@as(u8, 0), dry.code); const dj = try json(&f, dry.outp); try tt.expect(dj.object.get("dry_run").?.bool); try eq(@as(i64, 4), dj.object.get("cand").?.integer); try tt.expect(f.has("part/logs/a/old.log"));
const live = try exec(&f, &.{ "runz", "--live" }); try eq(@as(u8, 0), live.code); try tt.expect(has(live.outp, "live | rules 1 | old files 4 | moved 4")); try tt.expect(!f.has("part/logs/a/old.log")); try tt.expect(f.has("repo/zz-dele-auto/part/logs/a/old.log")); try tt.expect(f.has("part/logs/a/keep.db")); try tt.expect(!f.has("data/run-reti.lock"));
const list = try exec(&f, &.{ "list", "--max", "2", "--json" }); try eq(@as(u8, 0), list.code); try eq(@as(usize, 2), (try json(&f, list.outp)).object.get("rows").?.array.items.len); }
test "trash folder missing = 4 (no_trash), nothing moves" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.tree(); try confPut(&f, try f.at("nope/zz-dele-auto")); const resu = try exec(&f, &.{ "runz", "--live", "--json" }); try eq(@as(u8, 4), resu.code); try tt.expectEqualStrings("no_trash", (try json(&f, resu.outp)).object.get("code").?.string); try tt.expect(f.has("part/logs/a/old.log")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
