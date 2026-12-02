// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Dropbox adapter (app folder)
// Flo: get_metadata = has | upload with mode add, no rename = put | space usage
// I/O: Ctx + remote path + bytes (caller) > has bool, put done, Quot; typed errors
// ===================================================================
const std = @import("std"); const base = @import("nt-stor-base.zig"); const http = @import("nt-http-clie.zig");
const Spc = struct { used: u64 = 0, allocation: struct { allocated: u64 = 0 } = .{} };
pub fn has(ctx: *base.Ctx, remote: []const u8) !bool { const url = try std.fmt.allocPrint(ctx.aren, "{s}/2/files/get_metadata", .{ctx.cfg.drop_apiz_urlz}); const body = try std.json.Stringify.valueAlloc(ctx.aren, .{ .path = try std.fmt.allocPrint(ctx.aren, "/{s}", .{remote}) }, .{}); const resp = try base.callRaw(ctx, .POST, url, &.{}, "application/json", body); if (resp.code == 409) return false; try http.classify(resp.code, resp.body); return true; }
pub fn put(ctx: *base.Ctx, remote: []const u8, data: []const u8) !void { const url = try std.fmt.allocPrint(ctx.aren, "{s}/2/files/upload", .{ctx.cfg.drop_cont_urlz}); const arg = try std.json.Stringify.valueAlloc(ctx.aren, .{ .path = try std.fmt.allocPrint(ctx.aren, "/{s}", .{remote}), .mode = "add", .autorename = false, .mute = true }, .{}); const resp = try base.callRaw(ctx, .POST, url, &.{.{ .name = "Dropbox-API-Arg", .valu = arg }}, "application/octet-stream", data); if (resp.code == 409 and std.mem.indexOf(u8, resp.body, "conflict") != null) return; try http.classify(resp.code, resp.body); }
pub fn quota(ctx: *base.Ctx) !base.Quot { const url = try std.fmt.allocPrint(ctx.aren, "{s}/2/users/get_space_usage", .{ctx.cfg.drop_apiz_urlz}); const body = try base.call(ctx, .POST, url, &.{}, "", ""); const spc = std.json.parseFromSliceLeaky(Spc, ctx.aren, body, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return error.BadReply; return .{ .used = spc.used, .total = spc.allocation.allocated }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
