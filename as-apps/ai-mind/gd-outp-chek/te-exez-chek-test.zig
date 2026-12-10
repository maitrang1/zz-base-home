// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Real-exe tests: the built gd-outp-chek on a scratch conf: exit codes 0/2/4, text from --text, --file and stdin, JSON docs, size cap
// Flo: scratch conf + files > run zig-out/bin/gd-outp-chek with args (+ stdin) > assert exit code, stdout
// I/O: scratch folder only
// Run: zig build test -Dfile=te-exez-chek-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin");
const tt = std.testing; const eq = tt.expectEqual;
const Resu = struct { code: u8, outp: []const u8 };
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn exec(aa: std.mem.Allocator, conf: []const u8, args: []const []const u8, stdn: []const u8) !Resu { const cwdz = try std.process.currentPathAlloc(tt.io, aa); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "gd-outp-chek.exe" else "gd-outp-chek" })); try argv.appendSlice(aa, args); try argv.append(aa, "--conf"); try argv.append(aa, conf);
var child = try std.process.spawn(tt.io, .{ .argv = argv.items, .stdin = .pipe, .stdout = .pipe, .stderr = .ignore }); defer child.kill(tt.io); try child.stdin.?.writeStreamingAll(tt.io, stdn); child.stdin.?.close(tt.io); child.stdin = null; var buf: [4096]u8 = undefined; var rdr = child.stdout.?.readerStreaming(tt.io, &buf); const outp = try rdr.interface.allocRemaining(aa, .limited(1 << 20)); const term = try child.wait(tt.io); return .{ .code = switch (term) { .exited => |cc| cc, else => 255 }, .outp = outp }; }
test "help 0, usage 2, ok 0, rejected 4, file, stdin, JSON, too big" { var tmp = tt.tmpDir(.{}); defer tmp.cleanup(); var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{tmp.sub_path}); const conf = try std.fmt.allocPrint(aa, "{s}/c.json", .{root}); const file = try std.fmt.allocPrint(aa, "{s}/a.txt", .{root});
try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = conf, .data = "{\"text_maxz_kb\":1}" }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = file, .data = "{\"titl\":\"T\",\"capt\":\"C\"}" });
try eq(@as(u8, 0), (try exec(aa, conf, &.{"help"}, "")).code); try eq(@as(u8, 2), (try exec(aa, conf, &.{"chek"}, "")).code); try eq(@as(u8, 2), (try exec(aa, conf, &.{ "chek", "--prof", "none", "--text", "x" }, "")).code); try eq(@as(u8, 2), (try exec(aa, conf, &.{ "prof", "--text", "x" }, "")).code); try eq(@as(u8, 2), (try exec(aa, conf, &.{ "chek", "--prof", "text-line", "--file", "nope.txt" }, "")).code);
const pr = try exec(aa, conf, &.{"prof"}, ""); try eq(@as(u8, 0), pr.code); try tt.expect(has(pr.outp, "seoz-json | json")); const fo = try exec(aa, conf, &.{ "chek", "--prof", "copy-json", "--file", file }, ""); try eq(@as(u8, 0), fo.code); try tt.expect(has(fo.outp, "ok | profile copy-json"));
const si = try exec(aa, conf, &.{ "chek", "--prof", "text-line", "--json" }, "As an AI, line one\nline two"); try eq(@as(u8, 4), si.code); const doc = try std.json.parseFromSliceLeaky(std.json.Value, aa, std.mem.trim(u8, si.outp, " \r\n"), .{}); try eq(false, doc.object.get("okay").?.bool); try eq(@as(usize, 2), doc.object.get("whys").?.array.items.len);
const big = try aa.alloc(u8, 1100); @memset(big, 'a'); try eq(@as(u8, 2), (try exec(aa, conf, &.{ "chek", "--prof", "text-line" }, big)).code); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
