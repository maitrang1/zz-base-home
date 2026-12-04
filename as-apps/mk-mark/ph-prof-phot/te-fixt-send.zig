// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fixture: temp dirs, fake sign-in, photos, mock
// Flo: temp dir > data + photos + secrets folders > oauth.json with a fake token > mock server on a spare port > Conf pointing at it
// I/O: tests only; every path is under .zig-cache/tmp
// Run: used by the send, adapter and fresh tests
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const base = @import("nt-vend-base.zig"); const mock = @import("te-mock-serv.zig"); const send = @import("ru-phot-send.zig"); const ledg = @import("st-ledg-file.zig"); const phoz = @import("ru-phot-load.zig"); const imag = @import("te-fixt-phot.zig");
pub const BASE: i64 = 1000000000000;
pub const LOCA = cfgz.Loca{ .keyz = "main", .acct = "accounts/1", .loca = "locations/2" };
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, mk: mock.Mock, moku: bool, vctx: base.Vctx, ledp: []const u8,
pub fn init(self: *Fx, gbpz: bool, rtok: []const u8, extra: cfgz.Conf) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); self.moku = gbpz; const aa = self.ar.allocator(); const root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const dirz = try std.fmt.allocPrint(aa, "{s}/data", .{root}); const secr = try std.fmt.allocPrint(aa, "{s}/secr", .{root}); try std.Io.Dir.cwd().createDirPath(std.testing.io, secr); try std.Io.Dir.cwd().createDirPath(std.testing.io, try std.fmt.allocPrint(aa, "{s}/photos", .{dirz})); var conf = extra; conf.loca_list = &[_]cfgz.Loca{LOCA}; conf.time_secs = 1;
if (rtok.len > 0) { const body = try std.fmt.allocPrint(aa, "{{\"client_id\":\"CID\",\"client_secret\":\"SEC/1\",\"refresh_token\":\"{s}\"}}", .{rtok}); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fmt.allocPrint(aa, "{s}/oauth.json", .{secr}), .data = body }); }
if (gbpz) { try self.mk.sta2(std.testing.io); var buf: [64]u8 = undefined; const urlz = try aa.dupe(u8, self.mk.urlOf(&buf)); conf.vend_pick_main = "gbpz"; conf.gbpz_apiz_urlz = urlz; conf.gbpz_toke_urlz = try std.fmt.allocPrint(aa, "{s}/token", .{urlz}); } self.vctx = .{ .allo = aa, .gpaz = std.testing.allocator, .iozz = std.testing.io, .conf = conf, .dirz = dirz, .secr = secr }; self.ledp = try std.fmt.allocPrint(aa, "{s}/{s}", .{ dirz, conf.ledg_file_namz }); }
pub fn fini(self: *Fx) void { if (self.moku) self.mk.halt(); self.ar.deinit(); self.tmpz.cleanup(); }
pub fn sctx(self: *Fx, live: bool, mill: i64) send.Sctx { return .{ .vctx = self.vctx, .ledz = .empty, .ledp = self.ledp, .mill = mill, .live = live }; }
pub fn ledgAll(self: *Fx) ![]ledg.Entr { return ledg.load(self.vctx.allo, std.testing.io, self.ledp); }
pub fn photo(self: *Fx, rela: []const u8, byte: []const u8) !void { const path = try std.fmt.allocPrint(self.vctx.allo, "{s}/photos/{s}", .{ self.vctx.dirz, rela }); if (std.fs.path.dirname(path)) |dirn| try std.Io.Dir.cwd().createDirPath(std.testing.io, dirn); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = byte }); }
pub fn goodJpg(self: *Fx, rela: []const u8, seed: u8) !void { const byte = try imag.jpg(self.vctx.allo, 800, 600, imag.KB12); byte[byte.len - 1] = seed; try self.photo(rela, byte); }
pub fn have(self: *Fx, rela: []const u8) bool { const path = std.fmt.allocPrint(self.vctx.allo, "{s}/{s}", .{ self.vctx.dirz, rela }) catch return false; _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; } };
pub fn phot(idzz: []const u8, file: []const u8) phoz.Phot { return .{ .idzz = idzz, .loca = "main", .file = file }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
