// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Glossary post-pass: fix a machine translation with fixed find > replace pairs, per language
// Flo: parse {"_global":{"fixes":[[f,r]]},"<lang>":{...}} > pairs for one lang (global first, longest find first) > literal replace in order
// I/O: JSON text (may be empty = no fixes) > pairs; text > fixed text
// ===================================================================
const std = @import("std");
pub const Pair = struct { find: []const u8, repl: []const u8 };
fn longer(_: void, aaa: Pair, bbb: Pair) bool { return aaa.find.len > bbb.find.len; }
fn addGroup(allo: std.mem.Allocator, valu: std.json.Value, outp: *std.ArrayList(Pair)) !void { if (valu != .object) return; const fix = valu.object.get("fixes") orelse return; if (fix != .array) return error.BadGloss; const from = outp.items.len; for (fix.array.items) |row| { if (row != .array or row.array.items.len != 2 or row.array.items[0] != .string or row.array.items[1] != .string) return error.BadGloss; if (row.array.items[0].string.len == 0) continue; try outp.append(allo, .{ .find = row.array.items[0].string, .repl = row.array.items[1].string }); } std.mem.sort(Pair, outp.items[from..], {}, longer); }
pub fn pairsFor(allo: std.mem.Allocator, json: []const u8, lang: []const u8) ![]const Pair { var outp: std.ArrayList(Pair) = .empty; if (std.mem.trim(u8, json, " \t\r\n").len == 0) return outp.items; const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, json, .{}) catch return error.BadGloss; if (valu != .object) return error.BadGloss; if (valu.object.get("_global")) |glob| try addGroup(allo, glob, &outp); if (valu.object.get(lang)) |grp| try addGroup(allo, grp, &outp); return outp.items; }
pub fn applyAll(allo: std.mem.Allocator, text: []const u8, pairs: []const Pair) ![]const u8 { var cur: []const u8 = text; for (pairs) |pair| cur = try std.mem.replaceOwned(u8, allo, cur, pair.find, pair.repl); return cur; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
