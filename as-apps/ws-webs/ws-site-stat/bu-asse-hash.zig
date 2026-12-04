// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Content-hash engine CSS, JS and assets for cache busting
// Flo: kit assets + source/assets (same name = site wins) > strip file banners > non-CSS first: hash > CSS: url() refs to other assets rewritten > hash > outputs + asset.* vars
// I/O: Bld (kit_dir, src_dir, base path) > outputs under assets/, vars asset.<name> = URL path
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const kd = @import("st-kitz-data.zig");
pub const fa = @import("fs-file-atom.zig");
pub const CF = .{ .hash_len = @as(usize, 10), .max = @as(usize, 32 << 20), .end_mark = "___THIS_IS_THE_END___" };
pub const Item = struct { rel: []const u8, data: []const u8, from: []const u8 };
pub fn stripBanner(text: []const u8) []const u8 {
var t = text;
if (std.mem.startsWith(u8, t, "/* =")) {
if (std.mem.indexOf(u8, t, "*/")) |e| {
t = t[e + 2 ..];
if (std.mem.startsWith(u8, t, "\n")) t = t[1..];
}
} else if (std.mem.startsWith(u8, t, "// =")) {
while (std.mem.startsWith(u8, t, "//")) {
const nl = std.mem.indexOfScalar(u8, t, '\n') orelse return "";
t = t[nl + 1 ..];
}
}
if (std.mem.indexOf(u8, t, CF.end_mark)) |m| {
var s = m;
while (s > 0 and t[s - 1] != '\n') s -= 1;
t = t[0..s];
}
return t;
}
pub fn hashedName(a: std.mem.Allocator, rel: []const u8, data: []const u8) ![]const u8 {
const h = fa.sha256Hex(data);
const ext = std.fs.path.extension(rel);
const stem = rel[0 .. rel.len - ext.len];
return std.mem.concat(a, u8, &.{ stem, ".", h[0..CF.hash_len], ext });
}
pub fn isText(rel: []const u8) bool {
const exts = [_][]const u8{ ".css", ".js", ".mjs", ".svg", ".json", ".txt" };
for (exts) |e| if (std.mem.endsWith(u8, rel, e)) return true;
return false;
}
pub fn rewriteCss(a: std.mem.Allocator, css: []const u8, css_rel: []const u8, urls: *const std.StringHashMapUnmanaged([]const u8)) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
const dir = if (std.mem.lastIndexOfScalar(u8, css_rel, '/')) |k| css_rel[0 .. k + 1] else "";
while (std.mem.indexOfPos(u8, css, i, "url(")) |p| {
try out.appendSlice(a, css[i .. p + 4]);
const close = std.mem.indexOfScalarPos(u8, css, p + 4, ')') orelse {
i = p + 4;
continue;
};
const raw = std.mem.trim(u8, css[p + 4 .. close], " \t\"'");
const target = if (std.mem.startsWith(u8, raw, "./")) raw[2..] else raw;
const full = try std.mem.concat(a, u8, &.{ dir, target });
if (urls.get(full)) |u| {
try out.appendSlice(a, u);
} else try out.appendSlice(a, css[p + 4 .. close]);
try out.append(a, ')');
i = close + 1;
}
try out.appendSlice(a, css[i..]);
return out.toOwnedSlice(a);
}
pub fn run(b: *bc.Bld) !void {
const a = b.a;
var items: std.ArrayListUnmanaged(Item) = .empty;
const lang_pick = @import("bu-page-rend.zig").needsLangPick(b);
for (try kd.list(b.io, a, b.kit_dir, "assets/")) |k| {
if (std.mem.eql(u8, k.rel, "lang-pick.js") and !lang_pick) continue;
try items.append(a, .{ .rel = k.rel, .data = k.data, .from = "kit" });
}
const own = try b.srcPath("assets");
for (try fa.list(b.io, a, own, &.{})) |it| {
if (!fa.relSafe(it.rel)) return b.fail("asset name not allowed: source/assets/{s}", .{it.rel});
const data = try fa.read(b.io, a, try fa.under(a, own, it.rel), CF.max);
var replaced = false;
for (items.items) |*x| if (std.mem.eql(u8, x.rel, it.rel)) {
x.* = .{ .rel = it.rel, .data = data, .from = "source/assets" };
replaced = true;
};
if (!replaced) try items.append(a, .{ .rel = it.rel, .data = data, .from = "source/assets" });
}
var urls: std.StringHashMapUnmanaged([]const u8) = .empty;
for ([_]bool{ false, true }) |css_pass| {
for (items.items) |it| {
const is_css = std.mem.endsWith(u8, it.rel, ".css");
if (is_css != css_pass) continue;
var data = if (isText(it.rel)) stripBanner(it.data) else it.data;
if (is_css) data = try rewriteCss(a, data, it.rel, &urls);
const name = try hashedName(a, it.rel, data);
const rel = try std.mem.concat(a, u8, &.{ "assets/", name });
try b.outs.add(rel, data, "assets", .asset, it.from);
const url = b.path(try std.mem.concat(a, u8, &.{ "/", rel }));
try urls.put(a, it.rel, url);
try b.addVar(try std.mem.concat(a, u8, &.{ "asset.", it.rel }), url, false);
}
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
