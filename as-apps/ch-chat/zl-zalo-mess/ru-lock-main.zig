// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One-run lock and stop flag, files only, never deleted
// Flo: take (free or stale > write stamp) > touch (refresh stamp) > drop (write free) | stop flag file holds 1 or 0
// I/O: file path + clock ms (caller) > bool taken, Busy error; flag read as bool
// ===================================================================
const std = @import("std");
const CF = .{ .free = "free", .maxz = 64 };
fn readStamp(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) ?i64 { const txt = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch return null; defer allo.free(txt); const trm = std.mem.trim(u8, txt, " \r\n"); if (std.mem.eql(u8, trm, CF.free)) return null; return std.fmt.parseInt(i64, trm, 10) catch null; }
fn stamp(iozz: std.Io, path: []const u8, text: []const u8) !void { try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = path, .data = text }); }
pub fn take(allo: std.mem.Allocator, iozz: std.Io, path: []const u8, nowz: i64, stale: i64) !void { if (readStamp(allo, iozz, path)) |old| { if (nowz - old < stale) return error.Busy; } var buf: [24]u8 = undefined; try stamp(iozz, path, std.fmt.bufPrint(&buf, "{d}", .{nowz}) catch unreachable); }
pub fn touch(iozz: std.Io, path: []const u8, nowz: i64) void { var buf: [24]u8 = undefined; stamp(iozz, path, std.fmt.bufPrint(&buf, "{d}", .{nowz}) catch return) catch {}; }
pub fn drop(iozz: std.Io, path: []const u8) void { stamp(iozz, path, CF.free) catch {}; }
pub fn flagSet(iozz: std.Io, path: []const u8, onzz: bool) !void { try stamp(iozz, path, if (onzz) "1" else "0"); }
pub fn flagOn(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) bool { const txt = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch return false; defer allo.free(txt); return std.mem.startsWith(u8, std.mem.trim(u8, txt, " \r\n"), "1"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
