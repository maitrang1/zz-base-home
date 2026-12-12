// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built pr-prod-rank on a scratch conf over fake sources: exit codes 0/2, JSON docs, dry-run saves nothing, live saves a run (picks depend on the clock, slots cover every hour), list, lock released
// Flo: fixture + conf file > run zig-out/bin/pr-prod-rank with args > assert exit code, stdout, files
// I/O: scratch folder only; never the real data root
// Run: zig build test -Dfile=te-exez-rank-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const fx = @import("te-rank-fixt.zig");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn confPath(f: *fx.Fx) ![]const u8 { return std.fmt.allocPrint(f.ar.allocator(), "{s}/c.json", .{f.root}); }
// every hour is a slot, so a live run at any time of day has an open slot
fn confPut(f: *fx.Fx) !void { const aa = f.ar.allocator(); const tena = try std.json.Stringify.valueAlloc(aa, f.conf.data_loca_wind, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_loca_wind\":{s},\"data_loca_unix\":{s},\"part_iden\":\"" ++ fx.PART ++ "\",\"part_fold\":\"" ++ fx.FOLD ++ "\",\"slot_list\":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23],\"utcz_mins\":0}}", .{ tena, tena }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = try confPath(f), .data = text }); }
fn exec(f: *fx.Fx, args: []const []const u8) !Resu { const aa = f.ar.allocator(); const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "pr-prod-rank.exe" else "pr-prod-rank" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, try confPath(f)); const res = try std.process.run(aa, tt.io, .{ .argv = argv.items }); return .{ .code = switch (res.term) { .exited => |cc| cc, else => 255 }, .outp = res.stdout }; }
fn json(f: *fx.Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, f.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
test "usage 2; help 0; stat; dry-run saves nothing; live picks 2 and saves; list; lock gone" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.ppSeed(@as(i64, @intCast(std.Io.Clock.real.now(tt.io).toMilliseconds()))); try f.pmSeed(); try confPut(&f);
try eq(@as(u8, 2), (try exec(&f, &.{})).code); try eq(@as(u8, 0), (try exec(&f, &.{"help"})).code); try eq(@as(u8, 2), (try exec(&f, &.{"runz"})).code); try eq(@as(u8, 2), (try exec(&f, &.{ "runz", "--nich", "boat" })).code); try eq(@as(u8, 2), (try exec(&f, &.{ "list", "--nich", "cars", "--live" })).code);
const st = try exec(&f, &.{ "stat", "--nich", "cars", "--json" }); try eq(@as(u8, 0), st.code); try eq(true, (try json(&f, st.outp)).object.get("pp_found").?.bool);
const dr = try exec(&f, &.{ "runz", "--nich", "cars" }); try eq(@as(u8, 0), dr.code); try tt.expect(has(dr.outp, "live on Marketplace 5 (out of sale 1, too few photos 1)")); try tt.expect(has(dr.outp, "PICK C_p1")); try eq(false, f.has(f.dirz.outz));
const lv = try exec(&f, &.{ "runz", "--nich", "cars", "--live", "--json" }); try eq(@as(u8, 0), lv.code); try eq(@as(i64, 2), (try json(&f, lv.outp)).object.get("picks").?.integer); try eq(@as(i64, 2), try f.cntz(f.dirz.outz, "SELECT COUNT(*) FROM pick;"));
const ls = try exec(&f, &.{ "list", "--nich", "cars" }); try eq(@as(u8, 0), ls.code); try tt.expect(has(ls.outp, "picks 2")); try eq(false, f.has(try std.fs.path.join(f.ar.allocator(), &.{ f.dirz.data, "run-rank.lock" }))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
