// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared fixture for the real-exe tests: scratch conf, data dir, runner
// Flo: scratch conf + data dir > run zig-out/bin exe with args > Resu (code, stdout, stderr)
// I/O: spawns the built exe against scratch dirs only; never the live data dir
// Run: used by te-exez-cont-test.zig and te-exez-pick-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin");
pub const Resu = struct { code: u8, outp: []const u8, errz: []const u8 };
pub const HOUR: i64 = 3600000; pub const T0: i64 = 1796000000000;
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, exez: []const u8, conf: []const u8, datz: []const u8, datr: []const u8,
pub fn init(self: *Fx, extra: []const u8) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); const cwdz = try std.process.currentPathAlloc(std.testing.io, aa); self.exez = try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "cm-welc-mess.exe" else "cm-welc-mess" }); const root = try std.fs.path.join(aa, &.{ cwdz, ".zig-cache", "tmp", &self.tmpz.sub_path }); self.datz = try std.fs.path.join(aa, &.{ root, "data" }); self.datr = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}/data", .{self.tmpz.sub_path}); self.conf = try std.fs.path.join(aa, &.{ root, "c.json" }); try self.confSet(extra); }
pub fn confSet(self: *Fx, extra: []const u8) !void { const aa = self.ar.allocator(); const qdat = try std.json.Stringify.valueAlloc(aa, self.datz, .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_dirz_wind\":{s},\"data_dirz_unix\":{s}{s}}}", .{ qdat, qdat, extra }); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}/c.json", .{self.tmpz.sub_path}), .data = text }); }
pub fn fini(self: *Fx) void { self.ar.deinit(); self.tmpz.cleanup(); }
pub fn exec(self: *Fx, args: []const []const u8, withc: bool) !Resu { const aa = self.ar.allocator(); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, self.exez); try argv.appendSlice(aa, args); if (withc) { try argv.append(aa, "--conf"); try argv.append(aa, self.conf); } const res = try std.process.run(aa, std.testing.io, .{ .argv = argv.items }); const code: u8 = switch (res.term) { .exited => |cc| cc, else => 255 }; return .{ .code = code, .outp = res.stdout, .errz = res.stderr }; }
pub fn run(self: *Fx, args: []const []const u8) !Resu { return self.exec(args, true); }
pub fn runRaw(self: *Fx, args: []const []const u8) !Resu { return self.exec(args, false); }
pub fn have(self: *Fx) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, self.datr, .{}) catch return false; return true; }
pub fn snap(self: *Fx) ![]const u8 { const aa = self.ar.allocator(); var dirz = std.Io.Dir.cwd().openDir(std.testing.io, self.datr, .{ .iterate = true }) catch return ""; defer dirz.close(std.testing.io); var wlkr = try dirz.walk(aa); defer wlkr.deinit(); var lisz: std.ArrayList([]const u8) = .empty; while (try wlkr.next(std.testing.io)) |item| { if (item.kind != .file or std.mem.endsWith(u8, item.path, "-wal") or std.mem.endsWith(u8, item.path, "-shm")) continue; const full = try std.fmt.allocPrint(aa, "{s}/{s}", .{ self.datr, item.path }); const byte = try std.Io.Dir.cwd().readFileAlloc(std.testing.io, full, aa, .limited(1 << 24)); var hash: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(byte, &hash, .{}); try lisz.append(aa, try std.fmt.allocPrint(aa, "{s}:{d}:{x}", .{ item.path, byte.len, hash[0..8] })); } std.mem.sort([]const u8, lisz.items, {}, struct { fn lt(_: void, left: []const u8, righ: []const u8) bool { return std.mem.lessThan(u8, left, righ); } }.lt); return std.mem.join(aa, "|", lisz.items); }
pub fn json(self: *Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, self.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); }
pub fn seed(self: *Fx) !void { try std.testing.expectEqual(@as(u8, 0), (try self.run(&.{ "upse", "--tag", "*", "--chan", "msgr", "--lang", "vi", "--body", "Xin chào {name}!", "--repl", "Giá|price", "--repl", "Địa chỉ", "--live" })).code); try std.testing.expectEqual(@as(u8, 0), (try self.run(&.{ "upse", "--tag", "ad-spring", "--chan", "msgr", "--lang", "vi", "--body", "Chào {name}, ưu đãi xuân!", "--live" })).code); } };
pub fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
