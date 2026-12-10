// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built pp-post-send on a scratch conf over fake sources, tool exes that do not exist: exit codes 0/2/4, JSON docs, dry-run saves nothing, a post that cannot finish stays unsure and blocks runs until settled, lock released
// Flo: fixture + conf file > run zig-out/bin/pp-post-send with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root, never a real tool
// Run: zig build test -Dfile=te-exez-send-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-send-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
fn confPut(f: *fx.Fx) !void { const aa = f.ar.allocator(); const tena = try std.json.Stringify.valueAlloc(aa, f.conf.data_loca_wind, .{}); const miss = try std.json.Stringify.valueAlloc(aa, f.conf.fbzz_exez_wind, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_loca_wind\":{s},\"data_loca_unix\":{s},\"part_iden\":\"" ++ fx.PART ++ "\",\"part_fold\":\"" ++ fx.FOLD ++ "\",\"fbzz_exez_wind\":{s},\"fbzz_exez_unix\":{s},\"qpzz_exez_wind\":{s},\"qpzz_exez_unix\":{s},\"tool_secs\":10,\"run_maxz\":5,\"utcz_mins\":0}}", .{ tena, tena, miss, miss, miss, miss }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "pp-post-send.exe" else "pp-post-send" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; help 0; stat; dry-run saves nothing; unfinished post = unsure, blocks, settle; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.qpSeed(); try f.pmSeed(); try confPut(&f); try f.qpShift(@as(i64, @intCast(std.Io.Clock.real.now(tt.io).toMilliseconds())) - fx.NOW);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); try eq(@as(u8, 2), (try exec(&f, &.{"runz"})).code); try eq(@as(u8, 2), (try exec(&f, &.{ "runz", "--nich", "boat" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "list", "--nich", "cars", "--live" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "settle", "C_p1", "--nich", "cars", "--chan", "shor", "--stat", "skip" })).code);
const st = try exec(&f, &.{ "stat", "--nich", "cars", "--json" }); try eq(@as(u8, 0), st.code); const sj = try json(&f, st.outp); try eq(true, sj.object.get("qp_found").?.bool); try eq(false, sj.object.get("built").?.bool);
const dr = try exec(&f, &.{ "runz", "--nich", "cars" }); try eq(@as(u8, 0), dr.code); try tt.expect(has(dr.outp, "due 5 | ready 2 | blocked 3")); try tt.expect(has(dr.outp, "JPEG XL only")); try eq(false, f.has(f.dirz.outz)); try eq(@as(u8, 2), (try exec(&f, &.{ "settle", "C_p1", "--nich", "cars", "--chan", "shor", "--stat", "sent" })).code);
const lv = try exec(&f, &.{ "runz", "--nich", "cars", "--live" }); try eq(@as(u8, 4), lv.code); try tt.expect(has(lv.outp, "stopped:")); try eq(@as(i64, 1), try f.cntz(f.dirz.outz, "SELECT COUNT(*) FROM send WHERE stat='pend';"));
const un = try exec(&f, &.{ "runz", "--nich", "cars", "--live", "--json" }); try eq(@as(u8, 4), un.code); try tt.expectEqualStrings("unsure", (try json(&f, un.outp)).object.get("code").?.string);
const ls = try exec(&f, &.{ "list", "--nich", "cars", "--stat", "pend" }); try eq(@as(u8, 0), ls.code); try tt.expect(has(ls.outp, "C_p1 shor v1 | pend"));
const se = try exec(&f, &.{ "settle", "C_p1", "--nich", "cars", "--chan", "shor", "--stat", "fail", "--live" }); try eq(@as(u8, 0), se.code); try tt.expect(has(se.outp, "mark failed")); try eq(@as(i64, 1), try f.cntz(f.dirz.outz, "SELECT COUNT(*) FROM send WHERE stat='fail' AND qp_mark=0;"));
try eq(false, f.has(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-send.lock" }))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
