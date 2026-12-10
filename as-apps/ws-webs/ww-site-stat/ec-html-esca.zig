// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Escape HTML and XML text and attributes
// Flo: per byte: & < > " ' and { } (when asked) > entity ; writes into a list or returns a new slice
// I/O: arena, text > escaped text
// ===================================================================
pub const std = @import("std");
pub fn put(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), s: []const u8) !void {
for (s) |c| switch (c) {
'&' => try out.appendSlice(a, "&amp;"),
'<' => try out.appendSlice(a, "&lt;"),
'>' => try out.appendSlice(a, "&gt;"),
'"' => try out.appendSlice(a, "&quot;"),
'\'' => try out.appendSlice(a, "&#39;"),
'{' => try out.appendSlice(a, "&#123;"),
'}' => try out.appendSlice(a, "&#125;"),
else => try out.append(a, c),
};
}
pub fn esc(a: std.mem.Allocator, s: []const u8) ![]const u8 {
if (std.mem.indexOfAny(u8, s, "&<>\"'{}") == null) return s;
var out: std.ArrayListUnmanaged(u8) = .empty;
try put(a, &out, s);
return out.toOwnedSlice(a);
}
pub fn jsonInScript(a: std.mem.Allocator, json: []const u8) ![]const u8 {
return std.mem.replaceOwned(u8, a, json, "</", "<\\/");
}
pub const INLINE = [_][]const u8{ "a", "b", "strong", "em", "i", "u", "code", "span", "small", "sup", "sub", "abbr", "mark", "time", "q", "s", "del", "ins", "kbd" };
pub fn plain(a: std.mem.Allocator, html: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
var space = false;
const ents = [_][2][]const u8{ .{ "&amp;", "&" }, .{ "&lt;", "<" }, .{ "&gt;", ">" }, .{ "&quot;", "\"" }, .{ "&#39;", "'" }, .{ "&#123;", "{" }, .{ "&#125;", "}" }, .{ "&nbsp;", " " } };
while (i < html.len) {
const c = html[i];
if (c == '<') {
const e = std.mem.indexOfScalarPos(u8, html, i, '>') orelse html.len;
var n = i + 1;
if (n < html.len and html[n] == '/') n += 1;
var m = n;
while (m < html.len and std.ascii.isAlphanumeric(html[m])) m += 1;
const name = html[n..m];
var inline_tag = false;
for (INLINE) |t| if (std.ascii.eqlIgnoreCase(t, name)) {
inline_tag = true;
};
if (!inline_tag) space = true;
i = e + 1;
continue;
}
if (c == '&') {
var hit = false;
for (ents) |en| if (std.mem.startsWith(u8, html[i..], en[0])) {
if (space and out.items.len > 0) try out.append(a, ' ');
space = false;
try out.appendSlice(a, en[1]);
i += en[0].len;
hit = true;
break;
};
if (hit) continue;
}
if (c == ' ' or c == '\n' or c == '\t' or c == '\r') {
space = true;
i += 1;
continue;
}
if (space and out.items.len > 0) try out.append(a, ' ');
space = false;
try out.append(a, c);
i += 1;
}
return out.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
