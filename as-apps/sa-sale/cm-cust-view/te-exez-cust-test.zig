// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built cm-cust-view on a scratch conf (fake directory + store): exit codes 0/2/4, JSON docs, dry-run saves nothing, live saves, list, show, lock released, partner unset = 2, directory missing = 4
// Flo: fixture + conf file > run zig-out/bin/cm-cust-view with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real sources
// Run: zig build test -Dfile=te-exez-cust-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-cust-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn fileHas(path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(tt.io, path, .{}) catch return false; return true; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
fn confPut(f: *fx.Fx, part: []const u8) !void { const aa = f.ar.allocator(); const data = try std.json.Stringify.valueAlloc(aa, f.data, .{}); const dire = try std.json.Stringify.valueAlloc(aa, f.dire, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_loca_wind\":{s},\"data_loca_unix\":{s},\"dire_dbzz_wind\":{s},\"dire_dbzz_unix\":{s},\"part_iden\":\"{s}\",\"part_fold\":\"{s}\"}}", .{ data, data, dire, dire, part, if (part.len > 0) fx.FOLD else "" }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "cm-cust-view.exe" else "cm-cust-view" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; help 0; directory missing 4; stat; dry-run; live; list; show; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try confPut(&f, fx.PART);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); for ([_][]const []const u8{ &.{ "list", "--live" }, &.{ "stat", "--max", "3" }, &.{"show"}, &.{"zzzz"}, &.{ "list", "--kind", "x" }, &.{ "bild", "--kind", "both" }, &.{ "show", "a b" } }) |argv| try eq(@as(u8, 2), (try exec(&f, argv)).code);
const miss = try exec(&f, &.{ "bild", "--json" }); try eq(@as(u8, 4), miss.code); try tt.expectEqualStrings("no_dire", (try json(&f, miss.outp)).object.get("code").?.string); try f.direPut(); try f.storePut(2);
const stat = try exec(&f, &.{"stat"}); try eq(@as(u8, 0), stat.code); try tt.expect(has(stat.outp, "no view yet")); const dry = try exec(&f, &.{ "bild", "--json" }); try eq(@as(u8, 0), dry.code); const dj = try json(&f, dry.outp); try tt.expect(dj.object.get("dry_run").?.bool); try eq(@as(i64, 2), dj.object.get("both").?.integer); try tt.expect(!fileHas(f.dirz.outz));
const live = try exec(&f, &.{ "bild", "--live" }); try eq(@as(u8, 0), live.code); try tt.expect(has(live.outp, "live | both 2 (phone 1, name 1), partner only 0, zalo only 1")); try tt.expect(has(live.outp, "BOTH Ann Lee | pa_one | partner active +84…678 | zalo Seller X: 2 msgs")); try tt.expect(!has(live.outp, "345")); try tt.expect(!fileHas(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-cust.lock" })));
const list = try exec(&f, &.{ "list", "--kind", "zalo" }); try eq(@as(u8, 0), list.code); try tt.expect(has(list.outp, "1 people")); try tt.expect(has(list.outp, "zalo Cường | za-a1-u3")); const show = try exec(&f, &.{ "show", "pa_two", "--json" }); try eq(@as(u8, 0), show.code); try tt.expectEqualStrings("name", (try json(&f, show.outp)).object.get("link").?.string); try eq(@as(u8, 2), (try exec(&f, &.{ "show", "pa_none" })).code); try tt.expect(has((try exec(&f, &.{"stat"})).outp, "view: both 2, partner only 0, zalo only 1")); }
test "partner not set = 2 (no_part)" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try confPut(&f, ""); const resu = try exec(&f, &.{ "stat", "--json" }); try eq(@as(u8, 2), resu.code); try tt.expectEqualStrings("no_part", (try json(&f, resu.outp)).object.get("code").?.string); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
