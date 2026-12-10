// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Walk HTML tags and rewrite URL attributes
// Flo: scan "<" > skip comments, doctype, script/style bodies > tag name + attributes (quoted or bare) > callback may replace one URL or the whole tag > rebuilt HTML
// I/O: arena, HTML text, context pointer, callback > new HTML text (same bytes where nothing changed)
// ===================================================================
pub const std = @import("std");
pub const Attr = struct { name: []const u8, value: []const u8, quoted: bool };
pub const Tag = struct { name: []const u8, attrs: []const Attr, self_close: bool, raw: []const u8 };
pub const URL_ATTRS = [_][]const u8{ "src", "href", "srcset", "poster", "action", "data-src" };
pub fn get(t: Tag, name: []const u8) ?[]const u8 {
for (t.attrs) |x| if (std.ascii.eqlIgnoreCase(x.name, name)) return x.value;
return null;
}
pub fn isNameChar(c: u8) bool {
return std.ascii.isAlphanumeric(c) or c == '-' or c == '_' or c == ':' or c == '.';
}
pub fn parseTag(a: std.mem.Allocator, s: []const u8) !?struct { tag: Tag, len: usize } {
var i: usize = 1;
const ns = i;
while (i < s.len and isNameChar(s[i])) i += 1;
if (i == ns) return null;
const name = s[ns..i];
var attrs: std.ArrayListUnmanaged(Attr) = .empty;
var self_close = false;
while (i < s.len) {
while (i < s.len and std.ascii.isWhitespace(s[i])) i += 1;
if (i >= s.len) return null;
if (s[i] == '>') return .{ .tag = .{ .name = name, .attrs = try attrs.toOwnedSlice(a), .self_close = self_close, .raw = s[0 .. i + 1] }, .len = i + 1 };
if (s[i] == '/') {
self_close = true;
i += 1;
continue;
}
const an = i;
while (i < s.len and !std.ascii.isWhitespace(s[i]) and s[i] != '=' and s[i] != '>' and s[i] != '/') i += 1;
const aname = s[an..i];
if (aname.len == 0) {
i += 1;
continue;
}
var j = i;
while (j < s.len and std.ascii.isWhitespace(s[j])) j += 1;
if (j < s.len and s[j] == '=') {
j += 1;
while (j < s.len and std.ascii.isWhitespace(s[j])) j += 1;
if (j < s.len and (s[j] == '"' or s[j] == '\'')) {
const e = std.mem.indexOfScalarPos(u8, s, j + 1, s[j]) orelse return null;
try attrs.append(a, .{ .name = aname, .value = s[j + 1 .. e], .quoted = true });
i = e + 1;
} else {
const vs = j;
while (j < s.len and !std.ascii.isWhitespace(s[j]) and s[j] != '>') j += 1;
try attrs.append(a, .{ .name = aname, .value = s[vs..j], .quoted = false });
i = j;
}
} else {
try attrs.append(a, .{ .name = aname, .value = "", .quoted = false });
self_close = false;
}
self_close = false;
}
return null;
}
pub fn build(a: std.mem.Allocator, name: []const u8, attrs: []const Attr, self_close: bool) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.append(a, '<');
try out.appendSlice(a, name);
for (attrs) |x| {
try out.append(a, ' ');
try out.appendSlice(a, x.name);
if (x.value.len > 0 or x.quoted) {
try out.appendSlice(a, "=\"");
for (x.value) |c| if (c == '"') try out.appendSlice(a, "&quot;") else try out.append(a, c);
try out.append(a, '"');
}
}
if (self_close) try out.appendSlice(a, " /");
try out.append(a, '>');
return out.toOwnedSlice(a);
}
pub const TagFn = *const fn (ctx: *anyopaque, a: std.mem.Allocator, t: Tag) anyerror!?[]const u8;
pub fn rawTextEnd(s: []const u8, from: usize, name: []const u8) usize {
var i = from;
while (std.mem.indexOfPos(u8, s, i, "</")) |p| {
if (p + 2 + name.len <= s.len and std.ascii.eqlIgnoreCase(s[p + 2 .. p + 2 + name.len], name)) return p;
i = p + 2;
}
return s.len;
}
pub fn eachTag(a: std.mem.Allocator, html: []const u8, ctx: *anyopaque, f: TagFn) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
var changed = false;
while (std.mem.indexOfScalarPos(u8, html, i, '<')) |p| {
try out.appendSlice(a, html[i..p]);
const rest = html[p..];
if (std.mem.startsWith(u8, rest, "<!--")) {
const e = if (std.mem.indexOfPos(u8, html, p + 4, "-->")) |k| k + 3 else html.len;
try out.appendSlice(a, html[p..e]);
i = e;
continue;
}
if (rest.len < 2 or !std.ascii.isAlphabetic(rest[1])) {
try out.append(a, '<');
i = p + 1;
continue;
}
const pt = (try parseTag(a, rest)) orelse {
try out.append(a, '<');
i = p + 1;
continue;
};
const repl = try f(ctx, a, pt.tag);
if (repl) |r| {
try out.appendSlice(a, r);
changed = true;
} else try out.appendSlice(a, pt.tag.raw);
i = p + pt.len;
if (std.ascii.eqlIgnoreCase(pt.tag.name, "script") or std.ascii.eqlIgnoreCase(pt.tag.name, "style")) {
const e = rawTextEnd(html, i, pt.tag.name);
try out.appendSlice(a, html[i..e]);
i = e;
}
}
if (!changed) return html;
try out.appendSlice(a, html[i..]);
return out.toOwnedSlice(a);
}
pub const UrlFn = *const fn (ctx: *anyopaque, a: std.mem.Allocator, tag: []const u8, attr: []const u8, url: []const u8) anyerror!?[]const u8;
pub const UrlCtx = struct { ctx: *anyopaque, f: UrlFn };
pub fn urlTag(ctx: *anyopaque, a: std.mem.Allocator, t: Tag) anyerror!?[]const u8 {
const u: *UrlCtx = @ptrCast(@alignCast(ctx));
const attrs = try a.dupe(Attr, t.attrs);
var changed = false;
for (attrs) |*x| {
var known = false;
for (URL_ATTRS) |n| if (std.ascii.eqlIgnoreCase(n, x.name)) {
known = true;
};
if (!known or x.value.len == 0) continue;
if (std.ascii.eqlIgnoreCase(x.name, "srcset")) {
var parts: std.ArrayListUnmanaged(u8) = .empty;
var any = false;
var it = std.mem.splitScalar(u8, x.value, ',');
var first = true;
while (it.next()) |raw| {
const one = std.mem.trim(u8, raw, " \t\n");
if (one.len == 0) continue;
const sp = std.mem.indexOfAny(u8, one, " \t") orelse one.len;
const nu = try u.f(u.ctx, a, t.name, x.name, one[0..sp]);
if (!first) try parts.appendSlice(a, ", ");
first = false;
if (nu) |n| {
any = true;
try parts.appendSlice(a, n);
try parts.appendSlice(a, one[sp..]);
} else try parts.appendSlice(a, one);
}
if (any) {
x.value = parts.items;
changed = true;
}
} else if (try u.f(u.ctx, a, t.name, x.name, x.value)) |n| {
x.value = n;
changed = true;
}
}
if (!changed) return null;
return try build(a, t.name, attrs, t.self_close);
}
pub fn eachUrl(a: std.mem.Allocator, html: []const u8, ctx: *anyopaque, f: UrlFn) ![]const u8 {
var u = UrlCtx{ .ctx = ctx, .f = f };
return eachTag(a, html, &u, urlTag);
}
pub fn isRelative(u: []const u8) bool {
if (u.len == 0 or u[0] == '/' or u[0] == '#' or u[0] == '?' or std.mem.startsWith(u8, u, "{{")) return false;
const colon = std.mem.indexOfScalar(u8, u, ':') orelse return true;
const slash = std.mem.indexOfScalar(u8, u, '/') orelse u.len;
return colon > slash;
}
pub const T = struct {
pub fn up(_: *anyopaque, a: std.mem.Allocator, _: []const u8, _: []const u8, url: []const u8) anyerror!?[]const u8 {
if (!isRelative(url)) return null;
return try std.mem.concat(a, u8, &.{ "/p/", url });
}
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
