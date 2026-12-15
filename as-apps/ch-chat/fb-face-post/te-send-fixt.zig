// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test fixture: scratch folder, fake fb-face-webs, run context
// Flo: tmp folder > files > fake tool records each call > Ctx
// I/O: test calls > files under .zig-cache/tmp, recorded argv
// ===================================================================
const std = @import("std"); const tt = std.testing; const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const ps = @import("ru-post-send.zig"); const tool = @import("ru-tool-call.zig");
pub var codes: []const u8 = &.{}; pub var calls: usize = 0; pub var naps: usize = 0; pub var last: []const u8 = ""; pub var say: []const u8 = "done\n"; pub var dead = false; pub var gone = false;
pub fn fake(allo: std.mem.Allocator, iozz: std.Io, argv: []const []const u8, stdn: []const u8, secs: u32, cwd: []const u8) anyerror!tool.Outp { _ = iozz; _ = stdn; _ = secs; _ = cwd; const nth = calls; calls += 1; last = try std.mem.join(allo, " ", argv); if (gone) return error.ToolGone; if (dead) return error.ToolFail; return .{ .code = if (nth < codes.len) codes[nth] else 0, .text = say }; }
fn nap(iozz: std.Io, secs: u32) void { _ = iozz; _ = secs; naps += 1; }
pub const PART = cfgz.Part{ .iden = "pa_test", .fold = "a000/b000/c000", .acct = "shop", .loca = "Hanoi", .regi = "north" };
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmp: std.testing.TmpDir, root: []const u8 = "", dirz: dirs.Dirs = undefined,
pub fn init(self: *Fx) !void { self.ar = .init(tt.allocator); self.tmp = tt.tmpDir(.{}); const aa = self.ar.allocator(); const cwd = try std.process.currentPathAlloc(tt.io, aa); self.root = try std.fs.path.join(aa, &.{ cwd, ".zig-cache", "tmp", &self.tmp.sub_path }); const data = try std.fs.path.join(aa, &.{ self.root, "data" }); self.dirz = .{ .data = data, .grop = try std.fs.path.join(aa, &.{ data, "grou-list.json" }), .outz = try std.fs.path.joinZ(aa, &.{ data, "fb-face-post.db" }), .fbex = "fbex", .pdex = "pdex" }; codes = &.{}; calls = 0; naps = 0; last = ""; say = "done\n"; dead = false; gone = false; }
pub fn deinit(self: *Fx) void { self.tmp.cleanup(); self.ar.deinit(); }
pub fn put(self: *Fx, name: []const u8, data: []const u8) ![]const u8 { const path = try std.fs.path.join(self.ar.allocator(), &.{ self.root, name }); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = path, .data = data }); return path; }
pub fn has(self: *Fx, path: []const u8) bool { _ = self; _ = std.Io.Dir.cwd().statFile(tt.io, path, .{}) catch return false; return true; }
pub fn ctx(self: *Fx, live: bool, nowz: i64, conf: cfgz.Conf) ps.Ctx { return .{ .allo = self.ar.allocator(), .iozz = tt.io, .dirs = self.dirz, .conf = conf, .part = PART, .live = live, .nowz = nowz, .tool = fake, .nap = nap }; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
