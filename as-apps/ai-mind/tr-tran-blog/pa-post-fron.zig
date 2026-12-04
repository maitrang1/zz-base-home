// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Split a blog post into front matter and body; rebuild it with a new title and excerpt
// Flo: "---" block > raw text + title + excerpt values > build puts new title/excerpt into the first title:/excerpt: lines, other lines untouched
// I/O: post text > Post; error.BadPost when the --- block is missing or not closed
// ===================================================================
const std = @import("std");
pub const Post = struct { fmzz: []const u8, body: []const u8, titl: []const u8, exce: []const u8, has_titl: bool, has_exce: bool };
fn valOf(fmzz: []const u8, key: []const u8) ?[]const u8 { var itr = std.mem.splitScalar(u8, fmzz, '\n'); while (itr.next()) |raw| { const line = std.mem.trimEnd(u8, raw, "\r"); if (std.mem.startsWith(u8, line, key) and line.len > key.len and line[key.len] == ':') return std.mem.trim(u8, line[key.len + 1 ..], " \t"); } return null; }
fn lineEnd(raww: []const u8, aft: usize) ?usize { if (aft == raww.len) return aft; if (raww[aft] == '\n') return aft + 1; if (raww[aft] == '\r' and aft + 1 < raww.len and raww[aft + 1] == '\n') return aft + 2; return null; }
pub fn parse(raww: []const u8) !Post { var pos: usize = 0; if (std.mem.startsWith(u8, raww, "---\r\n")) pos = 5 else if (std.mem.startsWith(u8, raww, "---\n")) pos = 4 else return error.BadPost; var cur = pos - 1; while (std.mem.indexOfPos(u8, raww, cur, "\n---")) |hit| { const aft = hit + 4; const endz = lineEnd(raww, aft) orelse { cur = hit + 1; continue; };
const fmzz = std.mem.trimEnd(u8, raww[pos..hit], "\r"); const titl = valOf(fmzz, "title"); const exce = valOf(fmzz, "excerpt"); return .{ .fmzz = fmzz, .body = raww[endz..], .titl = titl orelse "", .exce = exce orelse "", .has_titl = titl != null, .has_exce = exce != null }; } return error.BadPost; }
fn putKey(allo: std.mem.Allocator, fmzz: []const u8, key: []const u8, valu: []const u8) ![]u8 { var outp: std.ArrayList(u8) = .empty; var itr = std.mem.splitScalar(u8, fmzz, '\n'); var done = false; var first = true; while (itr.next()) |line| { if (!first) try outp.append(allo, '\n'); first = false; if (!done and std.mem.startsWith(u8, line, key) and line.len > key.len and line[key.len] == ':') { done = true; try outp.appendSlice(allo, try std.fmt.allocPrint(allo, "{s}: {s}", .{ key, valu })); } else try outp.appendSlice(allo, line); } return outp.items; }
pub fn build(allo: std.mem.Allocator, post: Post, titl: []const u8, exce: []const u8, body: []const u8) ![]u8 { var fmzz: []const u8 = post.fmzz; if (post.has_titl) fmzz = try putKey(allo, fmzz, "title", titl); if (post.has_exce) fmzz = try putKey(allo, fmzz, "excerpt", exce); return std.fmt.allocPrint(allo, "---\n{s}\n---\n{s}", .{ fmzz, body }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
