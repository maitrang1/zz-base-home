// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the partner rewr file: missing, bad key, bad range, switches, caps
// Flo: temp dir > write the partner file > overlay on a Conf > assert rewr_call
// I/O: temp dirs only
// Run: zig build test -Dfile=cf-part-rewr-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const prt = @import("cf-part-rewr.zig"); const tt = std.testing; const eq = tt.expectEqual;
const allo = tt.allocator;
fn dirOf(tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
fn conf(enab: bool) cfgz.Conf { return .{ .rewr_call = .{ .enab = enab, .runz = 1, .dayz = 800 } }; }
fn withFile(tmpz: *std.testing.TmpDir, data: []const u8, conf2: *cfgz.Conf) !void { const dir = try dirOf(tmpz); defer allo.free(dir); const pth = try std.fmt.allocPrint(allo, "{s}/aa-conf-main.json", .{dir}); defer allo.free(pth); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = pth, .data = data }); var arena = std.heap.ArenaAllocator.init(allo); defer arena.deinit(); try prt.overlay(arena.allocator(), tt.io, conf2, dir); }
test "no partner file means off, even when the app switch is on" { var tmpz = tt.tmpDir(.{}); defer tmpz.cleanup(); const dir = try dirOf(&tmpz); defer allo.free(dir); var cf = conf(true); var arena = std.heap.ArenaAllocator.init(allo); defer arena.deinit(); try prt.overlay(arena.allocator(), tt.io, &cf, dir); try tt.expect(!cf.rewr_call.enab); }
test "partner on with the app on: its caps win, a missing cap keeps the app's" { var tmpz = tt.tmpDir(.{}); defer tmpz.cleanup(); var cf = conf(true); try withFile(&tmpz, "{\"rewr_call\":{\"enab\":true,\"runz\":5}}", &cf); try tt.expect(cf.rewr_call.enab); try eq(@as(u32, 5), cf.rewr_call.runz); try eq(@as(u32, 800), cf.rewr_call.dayz); }
test "the partner cannot turn it on while the app switch is off; a partner off stays off" { var tmpz = tt.tmpDir(.{}); defer tmpz.cleanup(); var cf = conf(false); try withFile(&tmpz, "{\"rewr_call\":{\"enab\":true,\"runz\":9}}", &cf); try tt.expect(!cf.rewr_call.enab); try eq(@as(u32, 1), cf.rewr_call.runz); var tm2 = tt.tmpDir(.{}); defer tm2.cleanup(); var c2 = conf(true); try withFile(&tm2, "{\"rewr_call\":{\"enab\":false,\"runz\":9}}", &c2); try tt.expect(!c2.rewr_call.enab); }
test "an unknown key, a wrong type or a bad range is refused" { var arena = std.heap.ArenaAllocator.init(allo); defer arena.deinit(); const ar = arena.allocator(); try tt.expectError(error.BadConfig, prt.pars(ar, "{\"rewr_call\":{\"enab\":true,\"tool_list\":[]}}", "p")); try tt.expectError(error.BadConfig, prt.pars(ar, "{\"nich_list\":{}}", "p")); try tt.expectError(error.BadConfig, prt.pars(ar, "{\"rewr_call\":{\"enab\":\"yes\"}}", "p")); try tt.expectError(error.BadConfig, prt.pars(ar, "{\"rewr_call\":{\"enab\":true,\"runz\":0}}", "p")); try tt.expectError(error.BadConfig, prt.pars(ar, "{\"rewr_call\":{\"enab\":true,\"dayz\":10001}}", "p")); try tt.expectError(error.BadConfig, prt.pars(ar, "not json", "p")); const ok = try prt.pars(ar, "\xEF\xBB\xBF{\"rewr_call\":{\"enab\":true,\"dayz\":10000}}", "p"); try tt.expect(ok.rewr_call.enab); }
test "an empty object is valid and means off" { var arena = std.heap.ArenaAllocator.init(allo); defer arena.deinit(); const part = try prt.pars(arena.allocator(), "{}", "p"); var cf = conf(true); prt.apply(&cf, part); try tt.expect(!cf.rewr_call.enab); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
