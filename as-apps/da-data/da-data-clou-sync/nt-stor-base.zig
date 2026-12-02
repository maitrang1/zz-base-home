// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared parts of every storage adapter
// Flo: Ctx (arena, clock, token, cache) > call with bearer token and deadline > path helpers
// I/O: Ctx + url + body (caller) > body text of a 2xx answer, or a typed error; Quot (used, total bytes)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const http = @import("nt-http-clie.zig");
pub const Quot = struct { used: u64 = 0, total: u64 = 0 };
pub const Ctx = struct { aren: std.mem.Allocator, perm: std.mem.Allocator, iozz: std.Io, cfg: cfgz.Conf, acce: []const u8, mill: u32, cache: std.StringHashMapUnmanaged([]const u8) = .empty };
pub fn callRaw(ctx: *Ctx, meth: std.http.Method, url: []const u8, heds: []const http.Hdr, ctyp: []const u8, body: []const u8) !http.Resp { const auth = try std.fmt.allocPrint(ctx.aren, "Bearer {s}", .{ctx.acce}); return http.request(ctx.aren, ctx.iozz, meth, url, heds, ctyp, body, auth, ctx.mill); }
pub fn call(ctx: *Ctx, meth: std.http.Method, url: []const u8, heds: []const http.Hdr, ctyp: []const u8, body: []const u8) ![]u8 { const resp = try callRaw(ctx, meth, url, heds, ctyp, body); try http.classify(resp.code, resp.body); return resp.body; }
pub fn pathEnc(allo: std.mem.Allocator, remote: []const u8) ![]u8 { var out: std.ArrayList(u8) = .empty; var itr = std.mem.splitScalar(u8, remote, '/'); var first = true; while (itr.next()) |seg| { if (!first) try out.append(allo, '/'); first = false; try out.appendSlice(allo, try http.urlEnc(allo, seg)); } return out.items; }
pub fn numOf(text: []const u8) u64 { return std.fmt.parseInt(u64, text, 10) catch 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
