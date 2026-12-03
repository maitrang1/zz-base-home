// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test fixture: temp folders, fake sign-in file, optional mock Google
// Flo: temp dir > data + secrets folders > oauth.json with a fake token > mock server on a spare port > Conf pointing at it
// I/O: tests only; every path is under .zig-cache/tmp
// Run: zig build test -Dfile=te-fixt-send.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const base = @import("nt-vend-base.zig"); const mock = @import("te-mock-serv.zig"); const send = @import("ru-post-send.zig"); const ledg = @import("st-ledg-file.zig");
pub const BASE: i64 = 1000000000000;
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, mk: mock.Mock, moku: bool, vctx: base.Vctx, ledp: []const u8,
pub fn init(self: *Fx, gbpz: bool, rtok: []const u8, extra: cfgz.Conf) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); self.moku = gbpz; const aa = self.ar.allocator(); const root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const dirz = try std.fmt.allocPrint(aa, "{s}/data", .{root}); const secr = try std.fmt.allocPrint(aa, "{s}/secr", .{root}); try std.Io.Dir.cwd().createDirPath(std.testing.io, secr); var conf = extra; conf.loca_list = &[_]cfgz.Loca{.{ .keyz = "main", .acct = "accounts/1", .loca = "locations/2" }}; conf.time_secs = 1;
if (rtok.len > 0) { const body = try std.fmt.allocPrint(aa, "{{\"client_id\":\"CID\",\"client_secret\":\"SEC/1\",\"refresh_token\":\"{s}\"}}", .{rtok}); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fmt.allocPrint(aa, "{s}/oauth.json", .{secr}), .data = body }); }
if (gbpz) { try self.mk.sta2(std.testing.io); var buf: [64]u8 = undefined; const urlz = try aa.dupe(u8, self.mk.urlOf(&buf)); conf.vend_pick_main = "gbpz"; conf.gbpz_apiz_urlz = urlz; conf.gbpz_toke_urlz = try std.fmt.allocPrint(aa, "{s}/token", .{urlz}); } self.vctx = .{ .allo = aa, .gpaz = std.testing.allocator, .iozz = std.testing.io, .conf = conf, .dirz = dirz, .secr = secr }; self.ledp = try std.fmt.allocPrint(aa, "{s}/{s}", .{ dirz, conf.ledg_file_namz }); }
pub fn fini(self: *Fx) void { if (self.moku) self.mk.halt(); self.ar.deinit(); self.tmpz.cleanup(); }
pub fn sctx(self: *Fx, live: bool, mill: i64) send.Sctx { return .{ .vctx = self.vctx, .ledz = .empty, .ledp = self.ledp, .mill = mill, .live = live }; }
pub fn ledgAll(self: *Fx) ![]ledg.Entr { return ledg.load(self.vctx.allo, std.testing.io, self.ledp); }
pub fn have(self: *Fx, rela: []const u8) bool { const path = std.fmt.allocPrint(self.vctx.allo, "{s}/{s}", .{ self.vctx.dirz, rela }) catch return false; _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
