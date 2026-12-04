// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared fixture for the exe contract tests: scratch conf, run helpers, hand-made ledger rows
// Flo: scratch tree under .zig-cache/tmp > conf with a scratch data dir and one open-all-day channel > spawn the built exe > read ledger back
// I/O: used by te-exez-cont-test.zig; never touches the live data dir
// ===================================================================
const std = @import("std"); const builtin = @import("builtin");
pub const Resu = struct { code: u8, outp: []const u8, errz: []const u8 };
pub const Opt = struct { extra: []const u8 = "" };
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, exez: []const u8, conf: []const u8, rel: []const u8, datr: []const u8,
pub fn init(self: *Fx, opt: Opt) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); const cwdz = try std.process.currentPathAlloc(std.testing.io, aa); self.exez = try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "tm-hour-gate.exe" else "tm-hour-gate" }); self.rel = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const root = try std.fs.path.join(aa, &.{ cwdz, self.rel }); const datz = try std.fs.path.join(aa, &.{ root, "data" }); self.datr = try std.fmt.allocPrint(aa, "{s}/data", .{self.rel}); self.conf = try std.fs.path.join(aa, &.{ root, "conf.json" }); const qd = try std.json.Stringify.valueAlloc(aa, datz, .{});
const chnz = if (opt.extra.len > 0) opt.extra else "[{\"chan_name\":\"zalo_oa\",\"open_hour\":0,\"close_hour\":0,\"tzof_mins\":0,\"cap_count\":3,\"cap_dayz\":7}]"; const body = try std.fmt.allocPrint(aa, "{{\"data_dirz_wind\":{s},\"data_dirz_unix\":{s},\"chan_list\":{s}}}", .{ qd, qd, chnz }); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fmt.allocPrint(aa, "{s}/conf.json", .{self.rel}), .data = body }); }
pub fn fini(self: *Fx) void { self.ar.deinit(); self.tmpz.cleanup(); }
pub fn spawn(self: *Fx, args: []const []const u8, withConf: bool) !Resu { const aa = self.ar.allocator(); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, self.exez); try argv.appendSlice(aa, args); if (withConf) { try argv.append(aa, "--conf"); try argv.append(aa, self.conf); } const res = try std.process.run(aa, std.testing.io, .{ .argv = argv.items }); const code: u8 = switch (res.term) { .exited => |cc| cc, else => 255 }; return .{ .code = code, .outp = res.stdout, .errz = res.stderr }; }
pub fn run(self: *Fx, args: []const []const u8) !Resu { return self.spawn(args, true); }
pub fn runRaw(self: *Fx, args: []const []const u8) !Resu { return self.spawn(args, false); }
pub fn mark(self: *Fx, cont: []const u8, chan: []const u8, now: i64, tail: []const []const u8) !Resu { const aa = self.ar.allocator(); var argv: std.ArrayList([]const u8) = .empty; const nowz = try std.fmt.allocPrint(aa, "{d}", .{now}); try argv.appendSlice(aa, &.{ "mark", "--cont", cont, "--chan", chan, "--now", nowz }); try argv.appendSlice(aa, tail); return self.run(argv.items); }
pub fn chek(self: *Fx, cont: []const u8, chan: []const u8, now: i64, tail: []const []const u8) !Resu { const aa = self.ar.allocator(); var argv: std.ArrayList([]const u8) = .empty; const nowz = try std.fmt.allocPrint(aa, "{d}", .{now}); try argv.appendSlice(aa, &.{ "chek", "--cont", cont, "--chan", chan, "--now", nowz }); try argv.appendSlice(aa, tail); return self.run(argv.items); }
pub fn ledg(self: *Fx) []const u8 { const aa = self.ar.allocator(); const full = std.fmt.allocPrint(aa, "{s}/hour-ledg.ndjson", .{self.datr}) catch return ""; return std.Io.Dir.cwd().readFileAlloc(std.testing.io, full, aa, .limited(1 << 20)) catch ""; }
pub fn ledgPut(self: *Fx, text: []const u8) !void { const aa = self.ar.allocator(); try std.Io.Dir.cwd().createDirPath(std.testing.io, self.datr); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fmt.allocPrint(aa, "{s}/hour-ledg.ndjson", .{self.datr}), .data = text }); }
pub fn dataHas(self: *Fx) bool { var dirz = std.Io.Dir.cwd().openDir(std.testing.io, self.datr, .{ .iterate = true }) catch return false; defer dirz.close(std.testing.io); var iter = dirz.iterate(); while (iter.next(std.testing.io) catch return true) |_| return true; return false; }
pub fn json(self: *Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, self.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
pub fn codeOf(self: *Fx, res: Resu) []const u8 { const doc = self.json(res.outp) catch return ""; const valu = doc.object.get("code") orelse return ""; return valu.string; } };
pub fn rowsOf(fx: *Fx) usize { return std.mem.count(u8, fx.ledg(), "\n"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
