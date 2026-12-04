// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: OneDrive adapter (personal account, own app folder)
// Flo: GET item by path = has | PUT content with conflict=fail = put | drive quota
// I/O: Ctx + remote path + bytes (caller) > has bool, put done, Quot; typed errors
// ===================================================================
const std = @import("std"); const base = @import("nt-stor-base.zig");
const Qut = struct { quota: struct { total: u64 = 0, used: u64 = 0 } = .{} };
fn itemUrl(ctx: *base.Ctx, remote: []const u8, tail: []const u8) ![]u8 { return std.fmt.allocPrint(ctx.aren, "{s}/me/drive/special/approot:/{s}{s}", .{ ctx.cfg.oned_apiz_urlz, try base.pathEnc(ctx.aren, remote), tail }); }
pub fn has(ctx: *base.Ctx, remote: []const u8) !bool { const resp = try base.callRaw(ctx, .GET, try itemUrl(ctx, remote, ""), &.{}, "", ""); if (resp.code == 404) return false; try @import("nt-http-clie.zig").classify(resp.code, resp.body); return true; }
pub fn put(ctx: *base.Ctx, remote: []const u8, data: []const u8) !void { const url = try itemUrl(ctx, remote, ":/content?@microsoft.graph.conflictBehavior=fail"); const resp = try base.callRaw(ctx, .PUT, url, &.{}, "application/octet-stream", data); if (resp.code == 409) return; try @import("nt-http-clie.zig").classify(resp.code, resp.body); }
pub fn quota(ctx: *base.Ctx) !base.Quot { const url = try std.fmt.allocPrint(ctx.aren, "{s}/me/drive?$select=quota", .{ctx.cfg.oned_apiz_urlz}); const body = try base.call(ctx, .GET, url, &.{}, "", ""); const qut = std.json.parseFromSliceLeaky(Qut, ctx.aren, body, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return error.BadReply; return .{ .used = qut.quota.used, .total = qut.quota.total }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
