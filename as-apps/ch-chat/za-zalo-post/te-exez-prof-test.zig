// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for prof: the built exe against a fake phone
// Flo: screens in a folder > run prof > check calls, state, exit codes
// I/O: fixed screens (tests) > pass or fail
// Run: zig build test -Dfile=te-exez-prof-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const T = std.testing;
const EXT = if (builtin.os.tag == .windows) ".exe" else ""; const EXE = "zig-out/bin/za-zalo-post" ++ EXT; const FAKE = "zig-out/test/te-fake-andr" ++ EXT; const IDEN = "pa_test1";
const PART = "data/pn-part-data/a000/b000/c000/" ++ IDEN ++ "/APPs-zzOWN.com/ch-chat/za-zalo-post";
const Rig = struct { tmpz: std.testing.TmpDir, aren: std.heap.ArenaAllocator, root: []const u8 = "",
fn up(self: *Rig, seri: bool, cap: u32) !void { self.tmpz = T.tmpDir(.{}); self.aren = std.heap.ArenaAllocator.init(T.allocator); const alo = self.aren.allocator(); self.root = try std.fmt.allocPrint(alo, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); try self.tmpz.dir.createDirPath(T.io, "phone"); try self.put("post.txt", "Xe đẹp giá tốt\nliên hệ ngay"); try self.put("car.jpg", "jpg bytes");
const phone = if (seri) try std.fmt.allocPrint(alo, "{s}/phone", .{self.root}) else ""; try self.put("conf.json", try std.fmt.allocPrint(alo, "{{\"data_dirz_wind\":\"{s}/data\",\"data_dirz_unix\":\"{s}/data\",\"part_list\":[{{\"part_iden\":\"{s}\",\"part_fold\":\"a000/b000/c000\",\"phone_iden\":\"{s}\"}}],\"chek_exec\":\"\",\"andr_exec\":\"" ++ FAKE ++ "\",\"andr_wait_msec\":0,\"andr_find_secs\":0,\"prof_cap_dayz\":{d},\"diar_steps\":[{{\"act\":\"tap\",\"find\":[\"Nhật ký\"]}},{{\"act\":\"text\",\"need\":\"text\"}},{{\"act\":\"pick\",\"find\":[\"id:chk\"],\"need\":\"medi\"}},{{\"act\":\"post\",\"find\":[\"Đăng\"]}}]}}", .{ self.root, self.root, IDEN, phone, cap }));
// screen0: the tab · screen1: typed text, a photo box · screen2: the post button · screen3: the feed again
try self.screen(0, "<node text=\"Nhật ký\" resource-id=\"\" content-desc=\"\" bounds=\"[0,900][100,1000]\" />"); try self.screen(1, "<node text=\"Xe đẹp giá tốt&#10;liên hệ ngay\" bounds=\"[0,100][500,300]\" /><node text=\"\" resource-id=\"com.zing.zalo:id/chk\" bounds=\"[0,400][90,490]\" />"); try self.screen(2, "<node text=\"Đăng\" bounds=\"[800,0][900,100]\" />"); try self.screen(3, "<node text=\"Nhật ký\" bounds=\"[0,900][100,1000]\" />"); }
fn down(self: *Rig) void { self.aren.deinit(); self.tmpz.cleanup(); }
fn put(self: *Rig, name: []const u8, data: []const u8) !void { try self.tmpz.dir.writeFile(T.io, .{ .sub_path = name, .data = data }); }
fn screen(self: *Rig, num: u32, nodes: []const u8) !void { const alo = self.aren.allocator(); try self.put(try std.fmt.allocPrint(alo, "phone/screen{d}.xml", .{num}), try std.fmt.allocPrint(alo, "<hierarchy rotation=\"0\">{s}</hierarchy>", .{nodes})); }
fn read(self: *Rig, name: []const u8) []const u8 { return self.tmpz.dir.readFileAlloc(T.io, name, self.aren.allocator(), .limited(1048576)) catch ""; }
fn run(self: *Rig, more: []const []const u8) !std.process.RunResult { const alo = self.aren.allocator(); try self.put("phone/at", "0"); var argv: std.ArrayList([]const u8) = .empty; try argv.appendSlice(alo, &.{ EXE, "--conf", try std.fmt.allocPrint(alo, "{s}/conf.json", .{self.root}), "prof", "--part", IDEN, "--text", try std.fmt.allocPrint(alo, "{s}/post.txt", .{self.root}), "--medi", try std.fmt.allocPrint(alo, "{s}/car.jpg", .{self.root}) }); try argv.appendSlice(alo, more); return std.process.run(alo, T.io, .{ .argv = argv.items }); } };
fn want(res: std.process.RunResult, code: u8, word: []const u8) !void { const got: u8 = switch (res.term) { .exited => |val| @intCast(val), else => 255 }; if (got != code or (std.mem.find(u8, res.stdout, word) == null and std.mem.find(u8, res.stderr, word) == null)) { std.debug.print("exit {d}, want {d} {s}\nout: {s}\nerr: {s}\n", .{ got, code, word, res.stdout, res.stderr }); return error.TestUnexpectedResult; } }
fn count(text: []const u8, word: []const u8) usize { return std.mem.count(u8, text, word); }
test "preview leaves the phone alone; try fills and stops before the post button; live posts once" { var rig: Rig = undefined; try rig.up(true, 3); defer rig.down();
try want(try rig.run(&.{}), 0, "nothing posted"); try T.expectEqualStrings("", rig.read("phone/calls.log"));
try want(try rig.run(&.{"--try"}), 0, "tried"); const dry = rig.read("phone/calls.log"); try T.expectEqual(@as(usize, 2), count(dry, "input tap")); try T.expect(count(dry, "ADB_INPUT_B64") == 1 and count(dry, "push ") == 1); try T.expect(count(dry, "ime set com.old/.Keys") == 1);
try want(try rig.run(&.{"--live"}), 0, "posted"); try T.expectEqual(@as(usize, 5), count(rig.read("phone/calls.log"), "input tap")); try want(try rig.run(&.{"--live"}), 0, "done"); try T.expectEqual(@as(usize, 5), count(rig.read("phone/calls.log"), "input tap")); }
test "a screen that does not match taps nothing more and saves what it saw; no phone id is 2" { var rig: Rig = undefined; try rig.up(true, 3); defer rig.down(); try rig.screen(0, "<node text=\"Nhật ký\" bounds=\"[0,0][9,9]\" /><node text=\"Nhật ký\" bounds=\"[20,0][29,9]\" />"); try want(try rig.run(&.{"--live"}), 4, "step 1"); try T.expectEqual(@as(usize, 0), count(rig.read("phone/calls.log"), "input tap")); try T.expect(count(rig.read(PART ++ "/prof-screen.xml"), "hierarchy") > 0);
var none: Rig = undefined; try none.up(false, 3); defer none.down(); try want(try none.run(&.{"--try"}), 2, "phone_iden"); }
test "an unsure post freezes until --again; the daily cap blocks" { var rig: Rig = undefined; try rig.up(true, 1); defer rig.down(); try rig.screen(3, "<node text=\"Đăng\" bounds=\"[800,0][900,100]\" />"); try want(try rig.run(&.{"--live"}), 4, "may or may not"); try want(try rig.run(&.{"--live"}), 4, "may or may not");
// a failed retry must not lift the freeze
try rig.screen(0, ""); try want(try rig.run(&.{ "--live", "--again" }), 4, "step 1"); try want(try rig.run(&.{"--live"}), 4, "may or may not"); try rig.screen(0, "<node text=\"Nhật ký\" bounds=\"[0,900][100,1000]\" />");
try rig.screen(3, "<node text=\"Nhật ký\" bounds=\"[0,900][100,1000]\" />"); try want(try rig.run(&.{ "--live", "--again" }), 0, "posted"); try want(try rig.run(&.{ "--live", "--again" }), 4, "cap"); }
test "a stop file halts before the phone is touched" { var rig: Rig = undefined; try rig.up(true, 3); defer rig.down(); try rig.tmpz.dir.createDirPath(T.io, PART); try rig.put(PART ++ "/stop", ""); try want(try rig.run(&.{"--live"}), 4, "stop file"); try T.expectEqualStrings("", rig.read("phone/calls.log")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
