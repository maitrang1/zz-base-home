// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the storage adapter by config name, one contract
// Flo: name > Vend > has / put / quota switch | Prov (urls, client id, scope) for sign-in
// I/O: vendor name + Ctx (caller) > adapter result; Prov for nt-oaut-pkce; error NoClient when the client id is empty
// ===================================================================
const std = @import("std"); const base = @import("nt-stor-base.zig"); const gdri = @import("nt-stor-gdri.zig"); const oned = @import("nt-stor-oned.zig"); const drop = @import("nt-stor-drop.zig"); const oaut = @import("nt-oaut-pkce.zig"); const cfgz = @import("cf-conf-load.zig");
pub const Vend = enum { gdri, oned, drop };
const CF = .{ .gsco = "https://www.googleapis.com/auth/drive.file", .osco = "Files.ReadWrite.AppFolder offline_access", .dsco = "", .dprt = 53682 };
pub fn vendOf(name: []const u8) !Vend { return std.meta.stringToEnum(Vend, name) orelse error.BadConfig; }
pub fn has(vend: Vend, ctx: *base.Ctx, remote: []const u8) !bool { return switch (vend) { .gdri => gdri.has(ctx, remote), .oned => oned.has(ctx, remote), .drop => drop.has(ctx, remote) }; }
pub fn put(vend: Vend, ctx: *base.Ctx, remote: []const u8, data: []const u8) !void { return switch (vend) { .gdri => gdri.put(ctx, remote, data), .oned => oned.put(ctx, remote, data), .drop => drop.put(ctx, remote, data) }; }
pub fn quota(vend: Vend, ctx: *base.Ctx) !base.Quot { return switch (vend) { .gdri => gdri.quota(ctx), .oned => oned.quota(ctx), .drop => drop.quota(ctx) }; }
pub fn provOf(vend: Vend, cfg: cfgz.Conf, secr: []const u8) !oaut.Prov { const clie = switch (vend) { .gdri => cfg.gdri_clie_idzz, .oned => cfg.oned_clie_idzz, .drop => cfg.drop_clie_idzz }; if (clie.len == 0) return error.NoClient; return switch (vend) { .gdri => .{ .auth = cfg.gdri_auth_urlz, .toke = cfg.gdri_toke_urlz, .clie = clie, .secr = secr, .scop = CF.gsco, .extr = "access_type=offline&prompt=consent", .host = "127.0.0.1", .port = cfg.auth_port_main }, .oned => .{ .auth = cfg.oned_auth_urlz, .toke = cfg.oned_toke_urlz, .clie = clie, .secr = secr, .scop = CF.osco, .host = "localhost", .port = cfg.auth_port_main }, .drop => .{ .auth = cfg.drop_auth_urlz, .toke = cfg.drop_toke_urlz, .clie = clie, .secr = secr, .scop = CF.dsco, .extr = "token_access_type=offline", .host = "localhost", .port = if (cfg.auth_port_main != 0) cfg.auth_port_main else CF.dprt } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
