// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Verdict for one app check: green when its status command ran, exited 0 and printed a JSON object without "ok": false; else red with a short reason
// Flo: exit code (null = did not run) + stdout > JSON object? > ok field > Verd
// I/O: exit code + text (caller) > Verd (stat gren | redz, note up to 200 bytes)
// ===================================================================
const std = @import("std");
const CF = .{ .notm = 200 };
pub const Verd = struct { stat: []const u8, note: []const u8 = "" };
// cut at a UTF-8 letter boundary
pub fn clip(text: []const u8) []const u8 { if (text.len <= CF.notm) return text; var endz: usize = CF.notm; while (endz > 0 and (text[endz] & 0xC0) == 0x80) endz -= 1; return text[0..endz]; }
fn strOf(objz: std.json.ObjectMap, keyz: []const u8) []const u8 { const valu = objz.get(keyz) orelse return ""; return if (valu == .string) valu.string else ""; }
pub fn appJudge(allo: std.mem.Allocator, code: ?u8, text: []const u8) !Verd { const exit = code orelse return .{ .stat = "redz", .note = "did not run (missing exe, timeout or crash)" }; const trim = std.mem.trim(u8, text, " \t\r\n"); const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, trim, .{}) catch null; const objz: ?std.json.ObjectMap = if (valu) |one| (if (one == .object) one.object else null) else null;
if (exit != 0) { const msgz = if (objz) |obj| strOf(obj, "msg") else ""; return .{ .stat = "redz", .note = clip(try std.fmt.allocPrint(allo, "exit {d}{s}{s}", .{ exit, if (msgz.len > 0) ": " else "", msgz })) }; }
const obj = objz orelse return .{ .stat = "redz", .note = "exit 0 but no JSON object" }; if (obj.get("ok")) |okz| { if (okz == .bool and !okz.bool) return .{ .stat = "redz", .note = clip(try std.fmt.allocPrint(allo, "ok false: {s}", .{strOf(obj, "msg")})) }; } return .{ .stat = "gren" }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
