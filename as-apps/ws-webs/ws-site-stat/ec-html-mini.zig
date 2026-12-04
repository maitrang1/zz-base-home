// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Safe HTML minify that keeps pre, textarea and scripts
// Flo: scan > <!-- --> dropped (except IE conditionals) > raw-text elements copied as they are > whitespace run: has newline ? "\n" : " " > text
// I/O: arena, HTML text > smaller HTML text (deterministic)
// ===================================================================
pub const std = @import("std");
pub const RAW = [_][]const u8{ "pre", "textarea", "script", "style" };
pub fn rawAt(s: []const u8, i: usize) ?[]const u8 {
if (s[i] != '<') return null;
for (RAW) |t| {
if (i + 1 + t.len <= s.len and std.ascii.eqlIgnoreCase(s[i + 1 .. i + 1 + t.len], t)) {
const after = i + 1 + t.len;
if (after >= s.len or s[after] == '>' or s[after] == ' ' or s[after] == '\n' or s[after] == '\t') return t;
}
}
return null;
}
pub fn closeOf(s: []const u8, from: usize, tag: []const u8) usize {
var i = from;
while (std.mem.indexOfPos(u8, s, i, "</")) |p| {
if (p + 2 + tag.len <= s.len and std.ascii.eqlIgnoreCase(s[p + 2 .. p + 2 + tag.len], tag)) {
const gt = std.mem.indexOfScalarPos(u8, s, p, '>') orelse return s.len;
return gt + 1;
}
i = p + 2;
}
return s.len;
}
pub fn minify(a: std.mem.Allocator, html: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.ensureTotalCapacity(a, html.len);
var i: usize = 0;
while (i < html.len) {
const c = html[i];
if (c == '<') {
if (std.mem.startsWith(u8, html[i..], "<!--") and !std.mem.startsWith(u8, html[i..], "<!--[if")) {
const e = std.mem.indexOfPos(u8, html, i + 4, "-->") orelse html.len;
i = @min(html.len, e + 3);
continue;
}
if (rawAt(html, i)) |tag| {
const e = closeOf(html, i, tag);
try out.appendSlice(a, html[i..e]);
i = e;
continue;
}
try out.append(a, c);
i += 1;
continue;
}
if (c == ' ' or c == '\t' or c == '\n' or c == '\r') {
var j = i;
var nl = false;
while (j < html.len and (html[j] == ' ' or html[j] == '\t' or html[j] == '\n' or html[j] == '\r')) : (j += 1) {
if (html[j] == '\n') nl = true;
}
if (out.items.len > 0) {
const last = &out.items[out.items.len - 1];
if (last.* == ' ' or last.* == '\n') {
if (nl) last.* = '\n';
} else try out.append(a, if (nl) '\n' else ' ');
}
i = j;
continue;
}
try out.append(a, c);
i += 1;
}
return out.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
