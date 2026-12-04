// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fixture for the real-exe contract tests: scratch conf + data dir, spawn, read back
// Flo: tmp dir > conf.json pointing at tmp/data > run zig-out/bin exe with --conf > exit code, stdout, stderr > file and JSON helpers
// I/O: scratch dirs only (tests) > Resu; never the live data dir
// ===================================================================
const std = @import("std"); const builtin = @import("builtin");
pub const Resu = struct { code: u8, outp: []const u8, errz: []const u8 };
pub const SICK = "{{\"plat\":\"meta\",\"acco\":\"act_1\",\"name\":\"Shop\",\"stat\":\"active\",\"ts_ms\":{d},\"paym_fail\":true,\"ads_disa\":2}}\n{{\"plat\":\"google\",\"acco\":\"123\",\"stat\":\"active\",\"ts_ms\":{d},\"admi_coun\":1}}\n";
pub const WELL = "{{\"plat\":\"meta\",\"acco\":\"act_1\",\"name\":\"Shop\",\"stat\":\"active\",\"ts_ms\":{d}}}\n{{\"plat\":\"google\",\"acco\":\"123\",\"stat\":\"active\",\"ts_ms\":{d},\"admi_coun\":2}}\n";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, exez: []const u8, conf: []const u8, rooz: []const u8, nowz: i64,
pub fn init(self: *Fx, extra: []const u8) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); const cwdz = try std.process.currentPathAlloc(std.testing.io, aa); self.exez = try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "ah-acco-heal.exe" else "ah-acco-heal" }); const root = try std.fs.path.join(aa, &.{ cwdz, ".zig-cache", "tmp", &self.tmpz.sub_path }); self.rooz = root; const datz = try std.fs.path.join(aa, &.{ root, "data" }); self.conf = try std.fs.path.join(aa, &.{ root, "conf.json" }); const qute = try std.json.Stringify.valueAlloc(aa, datz, .{}); const body = try std.fmt.allocPrint(aa, "{{\"data_dirz_wind\":{s},\"data_dirz_unix\":{s}{s}}}", .{ qute, qute, extra }); try self.tmpz.dir.writeFile(std.testing.io, .{ .sub_path = "conf.json", .data = body }); self.nowz = @intCast(std.Io.Clock.real.now(std.testing.io).toMilliseconds()); }
pub fn fini(self: *Fx) void { self.ar.deinit(); self.tmpz.cleanup(); }
pub fn spawn(self: *Fx, args: []const []const u8, conf: bool) !Resu { const aa = self.ar.allocator(); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, self.exez); try argv.appendSlice(aa, args); if (conf) { try argv.append(aa, "--conf"); try argv.append(aa, self.conf); } const res = try std.process.run(aa, std.testing.io, .{ .argv = argv.items }); const exit: u8 = switch (res.term) { .exited => |cc| cc, else => 255 }; return .{ .code = exit, .outp = res.stdout, .errz = res.stderr }; }
pub fn run(self: *Fx, args: []const []const u8) !Resu { return self.spawn(args, true); }
pub fn feed(self: *Fx, name: []const u8, body: []const u8) ![]const u8 { try self.tmpz.dir.writeFile(std.testing.io, .{ .sub_path = name, .data = body }); return std.fs.path.join(self.ar.allocator(), &.{ self.rooz, name }); }
pub fn snap(self: *Fx, comptime fmtz: []const u8, tszz: i64) ![]const u8 { return self.feed("snap.jsonl", try std.fmt.allocPrint(self.ar.allocator(), fmtz, .{ tszz, tszz })); }
pub fn read(self: *Fx, name: []const u8) []const u8 { return self.tmpz.dir.readFileAlloc(std.testing.io, name, self.ar.allocator(), .limited(1 << 20)) catch ""; }
pub fn json(self: *Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, self.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
pub fn num(self: *Fx, res: Resu, key: []const u8) !i64 { return (try self.json(res.outp)).object.get(key).?.integer; } };
pub fn code(res: Resu) u8 { return res.code; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
