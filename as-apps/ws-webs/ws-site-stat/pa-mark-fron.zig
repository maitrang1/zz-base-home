// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the front matter block of a post
// Flo: "---" first line ? read lines until "---" : no header > per line: key: value | key: [a, b] | key: then "- item" lines > typed Front + body + body start line
// I/O: arena, file text > Front{ fields, body, body_line } or error + Diag{ line, key, why }
// ===================================================================
pub const std = @import("std");
pub const clk = @import("ti-cloc-util.zig");
pub const Front = struct {
title: []const u8 = "",
description: []const u8 = "",
date: []const u8 = "",
updated: []const u8 = "",
excerpt: []const u8 = "",
cover: []const u8 = "",
tags: []const []const u8 = &.{},
author: []const u8 = "",
draft: bool = false,
og: []const u8 = "",
canonical: []const u8 = "",
body: []const u8 = "",
body_line: usize = 1,
has_header: bool = false,
};
pub const Diag = struct { line: usize = 0, key: []const u8 = "", why: []const u8 = "" };
pub const FrontErro = error{ BadFront, Unclosed };
pub const KEYS = [_][]const u8{ "title", "description", "date", "updated", "excerpt", "cover", "tags", "author", "draft", "og", "canonical" };
pub fn unquote(v: []const u8) []const u8 {
const t = std.mem.trim(u8, v, " \t");
if (t.len >= 2 and ((t[0] == '"' and t[t.len - 1] == '"') or (t[0] == '\'' and t[t.len - 1] == '\''))) return t[1 .. t.len - 1];
return t;
}
pub fn listOf(a: std.mem.Allocator, v: []const u8) ![]const []const u8 {
const t = std.mem.trim(u8, v, " \t");
const inner = if (t.len >= 2 and t[0] == '[' and t[t.len - 1] == ']') t[1 .. t.len - 1] else t;
var out: std.ArrayListUnmanaged([]const u8) = .empty;
var it = std.mem.splitScalar(u8, inner, ',');
while (it.next()) |x| {
const u = unquote(x);
if (u.len > 0) try out.append(a, u);
}
return out.toOwnedSlice(a);
}
pub fn set(a: std.mem.Allocator, f: *Front, key: []const u8, val: []const u8, d: *Diag) !void {
if (std.mem.eql(u8, key, "tags")) {
f.tags = try listOf(a, val);
return;
}
if (std.mem.eql(u8, key, "draft")) {
const v = unquote(val);
if (std.mem.eql(u8, v, "true")) {
f.draft = true;
} else if (std.mem.eql(u8, v, "false") or v.len == 0) {
f.draft = false;
} else {
d.why = "draft must be true or false";
return FrontErro.BadFront;
}
return;
}
const v = unquote(val);
if ((std.mem.eql(u8, key, "date") or std.mem.eql(u8, key, "updated")) and v.len > 0 and clk.parse(v) == null) {
d.why = "a date must look like 2026-10-26 or 2026-10-26T09:30:00Z";
return FrontErro.BadFront;
}
inline for (.{ "title", "description", "date", "updated", "excerpt", "cover", "author", "og", "canonical" }) |k| {
if (std.mem.eql(u8, key, k)) @field(f, k) = v;
}
}
pub fn parse(a: std.mem.Allocator, text_in: []const u8, d: *Diag) !Front {
const text = if (std.mem.startsWith(u8, text_in, "\xEF\xBB\xBF")) text_in[3..] else text_in;
var f = Front{ .body = text };
if (!(std.mem.startsWith(u8, text, "---\n") or std.mem.startsWith(u8, text, "---\r\n"))) return f;
f.has_header = true;
var pos: usize = std.mem.indexOfScalar(u8, text, '\n').? + 1;
var line: usize = 1;
var list_key: []const u8 = "";
var list: std.ArrayListUnmanaged([]const u8) = .empty;
while (pos <= text.len) {
const end = std.mem.indexOfScalarPos(u8, text, pos, '\n') orelse text.len;
const raw = std.mem.trimEnd(u8, text[pos..end], "\r");
line += 1;
const next = if (end < text.len) end + 1 else text.len;
if (std.mem.eql(u8, std.mem.trimEnd(u8, raw, " \t"), "---")) {
if (list_key.len > 0) f.tags = try list.toOwnedSlice(a);
f.body = text[next..];
f.body_line = line + 1;
return f;
}
const t = std.mem.trim(u8, raw, " \t");
if (t.len == 0 or t[0] == '#') {
if (end >= text.len) break;
pos = next;
continue;
}
if (std.mem.startsWith(u8, t, "- ") and list_key.len > 0) {
try list.append(a, unquote(t[2..]));
pos = next;
continue;
}
if (list_key.len > 0) {
f.tags = try list.toOwnedSlice(a);
list_key = "";
}
const colon = std.mem.indexOfScalar(u8, t, ':') orelse {
d.* = .{ .line = line, .why = "a header line must be key: value" };
return FrontErro.BadFront;
};
const key = std.mem.trim(u8, t[0..colon], " \t");
var known = false;
for (KEYS) |k| if (std.mem.eql(u8, k, key)) {
known = true;
};
if (!known) {
d.* = .{ .line = line, .key = key, .why = "unknown header key" };
return FrontErro.BadFront;
}
const val = t[colon + 1 ..];
if (std.mem.eql(u8, key, "tags") and std.mem.trim(u8, val, " \t").len == 0) {
list_key = "tags";
list = .empty;
} else {
d.line = line;
d.key = key;
try set(a, &f, key, val, d);
d.* = .{};
}
if (end >= text.len) break;
pos = next;
}
d.* = .{ .line = 1, .why = "the header starts with --- but never ends with ---" };
return FrontErro.Unclosed;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
