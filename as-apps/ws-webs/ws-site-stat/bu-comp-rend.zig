// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Render rich post blocks: video, gallery, callout, tabs, table
// Flo: name > check args > derived values (embed URL, gallery items, CSV rows, highlighted code) > component template + arg.* vars > token engine
// I/O: Comp context (templates, post folder, toc html, base vars), component name, args, rendered body > HTML for the component, or a token error naming the bad argument
// ===================================================================
pub const std = @import("std");
pub const ti = @import("bu-toke-inje.zig");
pub const tl = @import("bu-tmpl-load.zig");
pub const he = @import("ec-html-esca.zig");
pub const fa = @import("fs-file-atom.zig");
pub const mc = @import("pa-mark-code.zig");
pub const CF = .{ .csv_max = @as(usize, 2 << 20), .code_max = @as(usize, 1 << 20) };
pub const Comp = struct {
io: std.Io,
a: std.mem.Allocator,
tpl: *tl.Tpl,
post_dir: []const u8 = "",
toc_html: []const u8 = "",
};
pub const BODY = [_][]const u8{ "tabs", "tab", "callout", "details" };
pub const KNOWN = [_][]const u8{ "video", "audio", "gallery", "figure", "callout", "tabs", "tab", "details", "toc", "table", "code" };
pub fn hasBody(name: []const u8) bool {
for (BODY) |b| if (std.mem.eql(u8, b, name)) return true;
return false;
}
pub fn arg(args: []const ti.Arg, k: []const u8) ?[]const u8 {
for (args) |x| if (std.mem.eql(u8, x.k, k)) return x.v;
return null;
}
pub fn bad(err: *ti.Err, msg: []const u8) ti.TokErro {
err.msg = msg;
return ti.TokErro.Token;
}
pub fn embedOf(a: std.mem.Allocator, src: []const u8) !?[]const u8 {
const yt_prefixes = [_][]const u8{ "https://www.youtube.com/watch?v=", "https://youtube.com/watch?v=", "https://m.youtube.com/watch?v=", "https://youtu.be/", "https://www.youtube.com/embed/", "https://www.youtube.com/shorts/" };
for (yt_prefixes) |p| if (std.mem.startsWith(u8, src, p)) {
const rest = src[p.len..];
const end = std.mem.indexOfAny(u8, rest, "&?#/") orelse rest.len;
const id = rest[0..end];
if (id.len == 0) return null;
for (id) |c| if (!(std.ascii.isAlphanumeric(c) or c == '-' or c == '_')) return null;
return try std.mem.concat(a, u8, &.{ "https://www.youtube-nocookie.com/embed/", id });
};
const vm = "https://vimeo.com/";
if (std.mem.startsWith(u8, src, vm)) {
const id = src[vm.len..];
for (id) |c| if (!std.ascii.isDigit(c)) return null;
if (id.len == 0) return null;
return try std.mem.concat(a, u8, &.{ "https://player.vimeo.com/video/", id });
}
return null;
}
pub fn caption(a: std.mem.Allocator, args: []const ti.Arg) ![]const u8 {
const c = arg(args, "caption") orelse return "";
return std.mem.concat(a, u8, &.{ "<figcaption>", try he.esc(a, c), "</figcaption>" });
}
pub fn noPartial(_: *anyopaque, _: []const u8) anyerror!?ti.Src {
return null;
}
pub fn noString(_: *anyopaque, _: []const u8) ?[]const u8 {
return null;
}
pub fn noComp(_: *anyopaque, _: []const u8, _: []const ti.Arg, _: ?[]const u8, _: *ti.Err) anyerror![]const u8 {
return "";
}
pub fn fill(c: *Comp, tpl_name: []const u8, vars: []const ti.Var, err: *ti.Err) ![]const u8 {
const src = (try c.tpl.get("components", tpl_name)) orelse return bad(err, "component template missing (kit/components or source/components)");
var dummy: u8 = 0;
const j = ti.Job{ .a = c.a, .vars = vars, .hooks = .{ .ctx = &dummy, .partial = noPartial, .string = noString, .comp = noComp, .has_body = hasBody }, .err = err, .lenient = true };
return ti.inject(j, src.text, src.file, 1);
}
pub fn csvTable(a: std.mem.Allocator, text: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.appendSlice(a, "<table class=\"c-table\">\n");
var row_no: usize = 0;
var i: usize = 0;
while (i < text.len) {
var cells: std.ArrayListUnmanaged([]const u8) = .empty;
while (true) {
var cell: std.ArrayListUnmanaged(u8) = .empty;
if (i < text.len and text[i] == '"') {
i += 1;
while (i < text.len) {
if (text[i] == '"') {
if (i + 1 < text.len and text[i + 1] == '"') {
try cell.append(a, '"');
i += 2;
continue;
}
i += 1;
break;
}
try cell.append(a, text[i]);
i += 1;
}
}
while (i < text.len and text[i] != ',' and text[i] != '\n' and text[i] != '\r') : (i += 1) try cell.append(a, text[i]);
try cells.append(a, cell.items);
if (i < text.len and text[i] == ',') {
i += 1;
continue;
}
if (i < text.len and text[i] == '\r') i += 1;
if (i < text.len and text[i] == '\n') i += 1;
break;
}
if (cells.items.len == 1 and cells.items[0].len == 0) continue;
const t = if (row_no == 0) "th" else "td";
if (row_no == 0) try out.appendSlice(a, "<thead>\n") else if (row_no == 1) try out.appendSlice(a, "<tbody>\n");
try out.appendSlice(a, "<tr>");
for (cells.items) |cl| {
try out.print(a, "<{s}>", .{t});
try he.put(a, &out, cl);
try out.print(a, "</{s}>", .{t});
}
try out.appendSlice(a, "</tr>\n");
if (row_no == 0) try out.appendSlice(a, "</thead>\n");
row_no += 1;
}
if (row_no > 1) try out.appendSlice(a, "</tbody>\n");
try out.appendSlice(a, "</table>");
return out.toOwnedSlice(a);
}
pub fn postFile(c: *Comp, rel: []const u8, max: usize, err: *ti.Err) ![]const u8 {
if (!fa.relSafe(rel) or c.post_dir.len == 0) return bad(err, "src must be a file name inside the post folder");
const p = try fa.under(c.a, c.post_dir, rel);
return fa.read(c.io, c.a, p, max) catch bad(err, "src file not found in the post folder (or too big)");
}
pub fn render(c: *Comp, name: []const u8, args: []const ti.Arg, body: ?[]const u8, err: *ti.Err) ![]const u8 {
const a = c.a;
var known = false;
for (KNOWN) |k| if (std.mem.eql(u8, k, name)) {
known = true;
};
if (!known) return bad(err, "unknown component (video audio gallery figure callout tabs tab details toc table code)");
if (std.mem.eql(u8, name, "toc")) return c.toc_html;
if (std.mem.eql(u8, name, "table")) {
const src = arg(args, "src") orelse return bad(err, "table needs src=\"file.csv\"");
return csvTable(a, try postFile(c, src, CF.csv_max, err));
}
if (std.mem.eql(u8, name, "code")) {
const src = arg(args, "src") orelse return bad(err, "code needs src=\"file\"");
const text = try postFile(c, src, CF.code_max, err);
const lang = arg(args, "lang") orelse std.mem.trimStart(u8, std.fs.path.extension(src), ".");
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.print(a, "<pre><code class=\"language-{s}\">", .{try he.esc(a, lang)});
if (!try mc.highlight(a, &out, lang, text)) try he.put(a, &out, text);
try out.appendSlice(a, "</code></pre>");
return out.toOwnedSlice(a);
}
var vars: std.ArrayListUnmanaged(ti.Var) = .empty;
for (args) |x| try vars.append(a, .{ .k = try std.mem.concat(a, u8, &.{ "arg.", x.k }), .v = x.v });
try vars.append(a, .{ .k = "arg.caption", .v = try caption(a, args), .raw = true });
try vars.append(a, .{ .k = "c.body", .v = body orelse "", .raw = true });
var tpl_name = name;
if (std.mem.eql(u8, name, "video") or std.mem.eql(u8, name, "audio")) {
const src = arg(args, "src") orelse return bad(err, "needs src=\"...\"");
if (arg(args, "title") == null) try vars.append(a, .{ .k = "arg.title", .v = "" });
if (std.mem.eql(u8, name, "video")) {
if (try embedOf(a, src)) |emb| {
try vars.append(a, .{ .k = "arg.embed", .v = emb });
} else tpl_name = "video-file";
}
} else if (std.mem.eql(u8, name, "gallery")) {
const src = arg(args, "src") orelse return bad(err, "gallery needs src=\"a.jpg, b.jpg\"");
const alt = arg(args, "alt") orelse "";
var items: std.ArrayListUnmanaged(u8) = .empty;
var it = std.mem.splitScalar(u8, src, ',');
while (it.next()) |raw| {
const one = std.mem.trim(u8, raw, " ");
if (one.len == 0) continue;
try items.appendSlice(a, "<figure><img src=\"");
try he.put(a, &items, one);
try items.appendSlice(a, "\" alt=\"");
try he.put(a, &items, alt);
try items.appendSlice(a, "\"></figure>");
}
try vars.append(a, .{ .k = "arg.items", .v = items.items, .raw = true });
} else if (std.mem.eql(u8, name, "figure")) {
if (arg(args, "src") == null) return bad(err, "figure needs src=\"...\"");
if (arg(args, "alt") == null) try vars.append(a, .{ .k = "arg.alt", .v = "" });
} else if (std.mem.eql(u8, name, "callout")) {
const t = arg(args, "type") orelse "info";
const types = [_][]const u8{ "info", "tip", "warn", "danger" };
var ok = false;
for (types) |x| if (std.mem.eql(u8, x, t)) {
ok = true;
};
if (!ok) return bad(err, "callout type must be info, tip, warn or danger");
try vars.append(a, .{ .k = "arg.type", .v = t });
if (arg(args, "title") == null) try vars.append(a, .{ .k = "arg.title", .v = "" });
} else if (std.mem.eql(u8, name, "tab")) {
if (arg(args, "title") == null) return bad(err, "tab needs title=\"...\"");
} else if (std.mem.eql(u8, name, "details")) {
if (arg(args, "summary") == null) return bad(err, "details needs summary=\"...\"");
}
return fill(c, tpl_name, vars.items, err);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
