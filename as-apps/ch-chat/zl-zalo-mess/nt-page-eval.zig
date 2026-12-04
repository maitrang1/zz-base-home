// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Page calls over CDP: navigate and run one JS expression
// Flo: Page.navigate + wait load event | Runtime.evaluate (await promise, by value) > string result
// I/O: Conn + url or JS text (caller) > result text; errors Timeout CdpError
// ===================================================================
const std = @import("std"); const cdp = @import("nt-cdpz-sock.zig");
const CF = .{ .calz = 15000 };
pub fn quoted(aren: std.mem.Allocator, text: []const u8) ![]u8 { return std.json.Stringify.valueAlloc(aren, text, .{}); }
pub fn evalStr(aren: std.mem.Allocator, conn: *cdp.Conn, js: []const u8, mill: u32) ![]const u8 { const quo = try quoted(aren, js); const par = try std.fmt.allocPrint(aren, "{{\"expression\":{s},\"returnByValue\":true,\"awaitPromise\":true}}", .{quo}); const res = try conn.callJson(aren, "Runtime.evaluate", par, if (mill == 0) CF.calz else mill); if (res != .object) return error.CdpError; if (res.object.get("exceptionDetails") != null) return error.CdpError; const rez = res.object.get("result") orelse return error.CdpError; if (rez != .object) return error.CdpError; const val = rez.object.get("value") orelse return ""; return switch (val) { .string => |txt| txt, .integer => |num| try std.fmt.allocPrint(aren, "{d}", .{num}), .bool => |flg| if (flg) "true" else "false", else => "" }; }
pub fn navigate(aren: std.mem.Allocator, conn: *cdp.Conn, url: []const u8, mill: u32) !void { _ = try conn.callJson(aren, "Page.enable", "", CF.calz); var from = conn.evts.items.len; const quo = try quoted(aren, url); const par = try std.fmt.allocPrint(aren, "{{\"url\":{s}}}", .{quo}); _ = try conn.callJson(aren, "Page.navigate", par, CF.calz); if (try conn.evWait(aren, "Page.loadEventFired", &from, mill) == null) return error.Timeout; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
