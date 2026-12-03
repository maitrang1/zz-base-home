// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Swap the saved refresh token for a short access token
// Flo: read oauth.json from the secrets folder > POST refresh grant > read access_token > return Bearer header value
// I/O: Vctx (caller) > "Bearer <token>" (arena owned); typed NeedSecr, Unauth, Timeout; secrets never logged
// ===================================================================
const std = @import("std"); const base = @import("nt-vend-base.zig"); const http = @import("nt-http-clie.zig");
const CF = .{ .file = "oauth.json", .maxz = 8192, .ctyp = "application/x-www-form-urlencoded" };
const Oaut = struct { client_id: []const u8 = "", client_secret: []const u8 = "", refresh_token: []const u8 = "" };
const Tokn = struct { access_token: []const u8 = "" };
pub fn secrPath(allo: std.mem.Allocator, secr: []const u8) ![]u8 { return std.fs.path.join(allo, &.{ secr, CF.file }); }
pub fn secrHave(allo: std.mem.Allocator, iozz: std.Io, secr: []const u8) bool { const path = secrPath(allo, secr) catch return false; _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn pairOf(allo: std.mem.Allocator, name: []const u8, valu: []const u8) ![]u8 { return std.fmt.allocPrint(allo, "{s}={s}", .{ name, try http.urlEnc(allo, valu) }); }
pub fn tokeGet(vctx: base.Vctx) ![]const u8 { const allo = vctx.allo; const path = try secrPath(allo, vctx.secr); const byte = std.Io.Dir.cwd().readFileAlloc(vctx.iozz, path, allo, .limited(CF.maxz)) catch return error.NeedSecr; const oaut = std.json.parseFromSliceLeaky(Oaut, allo, byte, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return error.NeedSecr; if (oaut.client_id.len == 0 or oaut.client_secret.len == 0 or oaut.refresh_token.len == 0) return error.NeedSecr;
const form = try std.fmt.allocPrint(allo, "grant_type=refresh_token&{s}&{s}&{s}", .{ try pairOf(allo, "client_id", oaut.client_id), try pairOf(allo, "client_secret", oaut.client_secret), try pairOf(allo, "refresh_token", oaut.refresh_token) }); const resp = try http.request(vctx.gpaz, vctx.iozz, .POST, vctx.conf.gbpz_toke_urlz, &.{}, CF.ctyp, form, "", vctx.conf.time_secs * 1000); defer vctx.gpaz.free(resp.body); if (resp.code == 400 or resp.code == 401) return error.Unauth; try http.classify(resp.code, resp.body); const tokn = std.json.parseFromSliceLeaky(Tokn, allo, resp.body, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return error.BadReply; if (tokn.access_token.len == 0) return error.BadReply; return std.fmt.allocPrint(allo, "Bearer {s}", .{tokn.access_token}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
