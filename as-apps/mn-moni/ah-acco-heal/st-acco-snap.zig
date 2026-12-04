// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Latest snapshot per account: read, merge (newer wins), write atomically
// Flo: read acco-snap.json under the cap > merge new lines by plat + acco (older skipped, identical same, else replace) > write .part then rename
// I/O: data folder + snapshots (caller) > acco-snap.json; StatBad on damage, cap or write failure
// ===================================================================
const std = @import("std"); const snpz = @import("ru-snap-pars.zig"); const atom = @import("ut-file-atom.zig");
const CF = .{ .file = "acco-snap.json" };
const Body = struct { acco_list: []const snpz.Snap = &.{} };
pub const Merg = struct { list: []const snpz.Snap, newz: usize = 0, updt: usize = 0, same: usize = 0, oldz: usize = 0 };
pub fn snapRead(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u32) ![]const snpz.Snap { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const text = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(capz)) catch |err3| { if (err3 == error.FileNotFound) return &.{}; return error.StatBad; }; const body = std.json.parseFromSliceLeaky(Body, allo, text, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return error.StatBad; return body.acco_list; }
pub fn snapWrit(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u32, list: []const snpz.Snap) !void { std.Io.Dir.cwd().createDirPath(iozz, dirz) catch return error.StatBad; const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const text = try std.json.Stringify.valueAlloc(allo, Body{ .acco_list = list }, .{}); if (text.len > capz) return error.StatBad; atom.atomWrit(allo, iozz, path, text) catch return error.StatBad; } // never write a file the next read would refuse
pub fn acceIndx(list: []const snpz.Snap, plat: []const u8, acco: []const u8) ?usize { for (list, 0..) |item, indx| { if (std.mem.eql(u8, item.plat, plat) and std.mem.eql(u8, item.acco, acco)) return indx; } return null; }
pub fn snapMerg(allo: std.mem.Allocator, olds: []const snpz.Snap, news: []const snpz.Snap) !Merg { var list: std.ArrayList(snpz.Snap) = .empty; try list.appendSlice(allo, olds); var merg: Merg = .{ .list = &.{} }; for (news) |item| { const indx = acceIndx(list.items, item.plat, item.acco) orelse { try list.append(allo, item); merg.newz += 1; continue; }; const curr = list.items[indx]; if (item.ts_ms < curr.ts_ms) { merg.oldz += 1; continue; }
const one = try std.json.Stringify.valueAlloc(allo, curr, .{}); const two = try std.json.Stringify.valueAlloc(allo, item, .{}); if (std.mem.eql(u8, one, two)) { merg.same += 1; continue; } list.items[indx] = item; merg.updt += 1; } merg.list = list.items; return merg; } // an older snapshot never replaces a newer one
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
