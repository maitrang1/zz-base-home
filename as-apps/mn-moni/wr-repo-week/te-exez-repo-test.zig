// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built wr-repo-week on a scratch conf over fake sources: exit codes 0/2, JSON docs, dry-run saves nothing, live saves, list, show, lock released
// Flo: fixture + conf file > run zig-out/bin/wr-repo-week with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root
// Run: zig build test -Dfile=te-exez-repo-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-repo-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
fn confPut(f: *fx.Fx, part: []const u8) !void { const aa = f.ar.allocator(); const tena = try std.json.Stringify.valueAlloc(aa, f.conf.data_loca_wind, .{}); const fbac = try std.json.Stringify.valueAlloc(aa, f.dirz.fbac, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_loca_wind\":{s},\"data_loca_unix\":{s},\"part_iden\":\"{s}\",\"part_fold\":\"" ++ fx.FOLD ++ "\",\"fbzz_acct_wind\":{s},\"fbzz_acct_unix\":{s},\"utcz_mins\":0}}", .{ tena, tena, part, fbac, fbac }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "wr-repo-week.exe" else "wr-repo-week" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; help 0; stat; dry-run saves nothing; live saves; again = not saved; list; show; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.qpSeed(); try f.fbSeed(); try confPut(&f, fx.PART);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); for ([_][]const []const u8{ &.{ "list", "--live" }, &.{ "stat", "--max", "3" }, &.{ "list", "--week", "2026-W49" }, &.{"show"}, &.{"zzzz"} }) |argv| try eq(@as(u8, 2), (try exec(&f, argv)).code);
const stat = try exec(&f, &.{"stat"}); try eq(@as(u8, 0), stat.code); try tt.expect(has(stat.outp, "qp DBs 1 of 1 niches | fb accounts 2")); const dry = try exec(&f, &.{ "make", "--week", "2026-W49", "--json" }); try eq(@as(u8, 0), dry.code); const dj = try json(&f, dry.outp); try tt.expect(dj.object.get("dry_run").?.bool); try eq(@as(i64, -1), dj.object.get("vers").?.integer); try tt.expect(!f.has(f.dirz.outz));
const live = try exec(&f, &.{ "make", "--week", "2026-W49", "--live" }); try eq(@as(u8, 0), live.code); try tt.expect(has(live.outp, "live | saved as version 1")); try tt.expect(has(live.outp, "qp cars fbmp | week: new 2, slot 1")); try tt.expect(has((try exec(&f, &.{ "make", "--week", "2026-W49", "--live" })).outp, "not saved")); try tt.expect(!f.has(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-repo.lock" })));
const list = try exec(&f, &.{ "list", "--json" }); try eq(@as(usize, 1), (try json(&f, list.outp)).object.get("rows").?.array.items.len); const show = try exec(&f, &.{ "show", "2026-W49" }); try eq(@as(u8, 0), show.code); try tt.expect(has(show.outp, "fb main | listed 2, sold 1")); try eq(@as(u8, 2), (try exec(&f, &.{ "show", "2026-W40" })).code); }
test "partner not set = 2 (no_part)" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try confPut(&f, ""); const resu = try exec(&f, &.{ "stat", "--json" }); try eq(@as(u8, 2), resu.code); try tt.expectEqualStrings("no_part", (try json(&f, resu.outp)).object.get("code").?.string); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
