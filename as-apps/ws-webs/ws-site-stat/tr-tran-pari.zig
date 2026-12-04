// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Accept a translation only when its structure matches
// Flo: md: header fields compare > render both > counts + HTML skeleton compare > token lists compare ; html: skeleton (tags + non-text attributes, script/style bodies, '<' count) + tokens ; strings: tokens per value
// I/O: arena, source text, translated text > null = accepted, else the reason it was rejected
// ===================================================================
pub const std = @import("std");
pub const mh = @import("pa-mark-html.zig");
pub const mf = @import("pa-mark-fron.zig");
pub const ha = @import("pa-html-attr.zig");
pub fn lessStr(_: void, x: []const u8, y: []const u8) bool {
return std.mem.lessThan(u8, x, y);
}
pub fn tokens(a: std.mem.Allocator, text: []const u8) ![]const []const u8 {
var out: std.ArrayListUnmanaged([]const u8) = .empty;
var i: usize = 0;
while (std.mem.indexOfPos(u8, text, i, "{{")) |p| {
const e = std.mem.indexOfPos(u8, text, p + 2, "}}") orelse break;
try out.append(a, text[p .. e + 2]);
i = e + 2;
}
std.mem.sort([]const u8, out.items, {}, lessStr);
return out.toOwnedSlice(a);
}
pub fn sameList(x: []const []const u8, y: []const []const u8) bool {
if (x.len != y.len) return false;
for (x, y) |p, q| if (!std.mem.eql(u8, p, q)) return false;
return true;
}
pub fn strings(a: std.mem.Allocator, src: []const u8, out: []const u8) !?[]const u8 {
if (std.mem.trim(u8, out, " \t\r\n").len == 0) return "empty translation";
if (!sameList(try tokens(a, src), try tokens(a, out))) return "tokens {{...}} changed";
return null;
}
pub fn markdown(a: std.mem.Allocator, src: []const u8, out: []const u8) !?[]const u8 {
var d = mf.Diag{};
const fs = mf.parse(a, src, &d) catch return "source header does not parse";
const fo = mf.parse(a, out, &d) catch return "the translation's header does not parse";
if (fs.has_header and !fo.has_header) return "the translation lost its header";
if (fo.title.len == 0 and fs.title.len > 0) return "the translation has no title";
inline for (.{ "date", "updated", "cover", "author", "og", "canonical" }) |k| {
if (!std.mem.eql(u8, @field(fs, k), @field(fo, k))) return "a fixed header field (date, cover, author, og, canonical) changed";
}
if (fs.draft != fo.draft) return "draft changed";
if (!sameList(fs.tags, fo.tags)) return "tags changed";
const rs = try mh.render(a, fs.body, .{ .tokens = true });
const ro = try mh.render(a, fo.body, .{ .tokens = true });
if (!std.meta.eql(rs.counts, ro.counts)) return "structure changed (headings, links, images, code blocks, components or tables)";
if (try sameSkeleton(a, rs.html, ro.html)) |why| return why;
if (!sameList(try tokens(a, fs.body), try tokens(a, fo.body))) return "tokens {{...}} changed";
return null;
}
pub const TEXT_ATTRS = [_][]const u8{ "alt", "title", "aria-label", "placeholder", "lang", "value" };
pub fn isText(t: ha.Tag, name: []const u8) bool {
for (TEXT_ATTRS) |n| if (std.ascii.eqlIgnoreCase(n, name)) return true;
return std.ascii.eqlIgnoreCase(name, "content") and ha.get(t, "http-equiv") == null;
}
pub const Skel = struct { doc: []const u8, a: std.mem.Allocator, tags: std.ArrayListUnmanaged([]const u8) = .empty, bodies: std.ArrayListUnmanaged([]const u8) = .empty, lts: usize = 0 };
pub fn see(ctx: *anyopaque, a: std.mem.Allocator, t: ha.Tag) anyerror!?[]const u8 {
const s: *Skel = @ptrCast(@alignCast(ctx));
var keep: std.ArrayListUnmanaged([]const u8) = .empty;
for (t.attrs) |x| if (!isText(t, x.name)) try keep.append(a, try std.mem.concat(a, u8, &.{ try std.ascii.allocLowerString(a, x.name), "=", x.value }));
std.mem.sort([]const u8, keep.items, {}, lessStr);
var sig: std.ArrayListUnmanaged(u8) = .empty;
try sig.appendSlice(a, try std.ascii.allocLowerString(a, t.name));
for (keep.items) |k| {
try sig.append(a, ' ');
try sig.appendSlice(a, k);
}
try s.tags.append(s.a, sig.items);
if (std.ascii.eqlIgnoreCase(t.name, "script") or std.ascii.eqlIgnoreCase(t.name, "style")) {
const at = @intFromPtr(t.raw.ptr) -% @intFromPtr(s.doc.ptr);
if (at <= s.doc.len and at + t.raw.len <= s.doc.len) {
const from = at + t.raw.len;
const close = try std.mem.concat(a, u8, &.{ "</", t.name });
const e = std.ascii.findIgnoreCasePos(s.doc, from, close) orelse s.doc.len;
try s.bodies.append(s.a, s.doc[from..e]);
}
}
return null;
}
pub fn skeleton(a: std.mem.Allocator, doc: []const u8) !Skel {
var s = Skel{ .doc = doc, .a = a, .lts = std.mem.count(u8, doc, "<") };
_ = try ha.eachTag(a, doc, &s, see);
std.mem.sort([]const u8, s.tags.items, {}, lessStr);
std.mem.sort([]const u8, s.bodies.items, {}, lessStr);
return s;
}
pub fn sameSkeleton(a: std.mem.Allocator, src: []const u8, out: []const u8) !?[]const u8 {
const s = try skeleton(a, src);
const o = try skeleton(a, out);
if (s.tags.items.len != o.tags.items.len) return "the number of HTML tags changed";
if (!sameList(s.tags.items, o.tags.items)) return "an HTML tag, URL or attribute changed (only text, alt, title and aria-label may be translated)";
if (!sameList(s.bodies.items, o.bodies.items)) return "a script or style changed";
if (s.lts != o.lts) return "the HTML markup changed (a '<' was added or removed)";
return null;
}
pub fn html(a: std.mem.Allocator, src: []const u8, out: []const u8) !?[]const u8 {
if (try sameSkeleton(a, src, out)) |why| return why;
if (!sameList(try tokens(a, src), try tokens(a, out))) return "tokens {{...}} changed";
return null;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
