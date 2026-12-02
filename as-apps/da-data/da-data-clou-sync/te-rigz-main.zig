// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test rig: mock vendor server + config pointing at it + adapter context
// Flo: up (start mock, build conf with every vendor url on the mock) > ctx for adapter calls > down (stop mock, free arena)
// I/O: scratch state (test) > Rig with Conf, Ctx, Mock; no real network, no real account
// ===================================================================
const std = @import("std"); const mock = @import("te-mock-serv.zig"); const base = @import("nt-stor-base.zig"); const cfgz = @import("cf-conf-load.zig");
pub const Rig = struct { mk: mock.Mock, arn: std.heap.ArenaAllocator, cfg: cfgz.Conf, ctx: base.Ctx, urlz: []const u8,
pub fn up(self: *Rig) !void { try self.mk.sta2(std.testing.io); self.arn = std.heap.ArenaAllocator.init(std.testing.allocator); const allo = self.arn.allocator(); var buf: [64]u8 = undefined; self.urlz = try allo.dupe(u8, self.mk.urlOf(&buf)); var cfg: cfgz.Conf = .{}; cfg.gdri_apiz_urlz = self.urlz; cfg.gdri_toke_urlz = try std.fmt.allocPrint(allo, "{s}/token", .{self.urlz}); cfg.oned_apiz_urlz = try std.fmt.allocPrint(allo, "{s}", .{self.urlz}); cfg.oned_toke_urlz = cfg.gdri_toke_urlz; cfg.drop_apiz_urlz = self.urlz; cfg.drop_cont_urlz = self.urlz; cfg.drop_toke_urlz = cfg.gdri_toke_urlz; cfg.retr_back_msec = 100; cfg.auth_open_mode = false; self.cfg = cfg; self.ctx = .{ .aren = allo, .perm = allo, .iozz = std.testing.io, .cfg = cfg, .acce = "AT1", .mill = 5000 }; }
pub fn down(self: *Rig) void { self.mk.halt(); self.arn.deinit(); }
pub fn fresh(self: *Rig) base.Ctx { return .{ .aren = self.arn.allocator(), .perm = self.arn.allocator(), .iozz = std.testing.io, .cfg = self.cfg, .acce = "AT1", .mill = 5000 }; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
