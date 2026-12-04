// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared parts of the Drive and Sheets adapters
// Flo: Ctx (arena, clock, token, pace) > call with bearer token and deadline > typed error on non-2xx > query and JSON helpers
// I/O: Ctx + url + body (caller) > body text of a 2xx answer, or a typed error; Quot (used, total bytes)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const http = @import("nt-http-clie.zig");
pub const Quot = struct { used: u64 = 0, total: u64 = 0 };
pub const Ctx = struct { aren: std.mem.Allocator, iozz: std.Io, cfg: cfgz.Conf, acce: []const u8, mill: u32, lass: i64 = 0, hits: u32 = 0 };
pub const Jopt = std.json.ParseOptions{ .ignore_unknown_fields = true, .allocate = .alloc_always };
pub fn callRaw(ctx: *Ctx, meth: std.http.Method, url: []const u8, heds: []const http.Hdr, ctyp: []const u8, body: []const u8) !http.Resp { const auth = try std.fmt.allocPrint(ctx.aren, "Bearer {s}", .{ctx.acce}); ctx.hits += 1; return http.request(ctx.aren, ctx.iozz, meth, url, heds, ctyp, body, auth, ctx.mill); }
pub fn call(ctx: *Ctx, meth: std.http.Method, url: []const u8, heds: []const http.Hdr, ctyp: []const u8, body: []const u8) ![]u8 { const resp = try callRaw(ctx, meth, url, heds, ctyp, body); try http.classify(resp.code, resp.body); return resp.body; }
pub fn nowMs(iozz: std.Io) i64 { return @intCast(std.Io.Clock.real.now(iozz).toMilliseconds()); }
pub fn pace(ctx: *Ctx) void { const gap: i64 = ctx.cfg.shee_gapp_msec; const now = nowMs(ctx.iozz); const wait = ctx.lass + gap - now; if (ctx.lass > 0 and wait > 0) std.Io.sleep(ctx.iozz, .fromMilliseconds(wait), .awake) catch {}; ctx.lass = nowMs(ctx.iozz); }
pub fn qEsc(allo: std.mem.Allocator, text: []const u8) ![]u8 { var out: std.ArrayList(u8) = .empty; for (text) |chr| { if (chr == '\'' or chr == '\\') try out.append(allo, '\\'); try out.append(allo, chr); } return out.toOwnedSlice(allo); }
pub fn numOf(text: []const u8) u64 { return std.fmt.parseInt(u64, text, 10) catch 0; }
pub fn jsonStr(allo: std.mem.Allocator, text: []const u8) ![]u8 { return std.json.Stringify.valueAlloc(allo, text, .{}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
