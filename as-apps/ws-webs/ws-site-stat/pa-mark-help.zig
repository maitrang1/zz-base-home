// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Markdown block parser helpers and entry
// Flo: split lines > per line: continue open blocks > try block starts > lazy paragraph or add text > finalize all > link reference defs > inline-parse paragraphs, headings, cells
// I/O: arena, Markdown text, Opts > *Node document tree (inlines parsed)
// ===================================================================
pub const std = @import("std");
pub const nd = @import("pa-mark-node.zig");
pub const il = @import("pa-mark-inli.zig");
const zhome = @import("pa-mark-pars.zig");
const Node = zhome.Node;
const Opts = zhome.Opts;
const P = zhome.P;
pub fn isSpaceTab(c: u8) bool {
return c == ' ' or c == '\t';
}
pub fn maybeSpecial(c: u8) bool {
return switch (c) {
'#', '`', '~', '*', '+', '_', '=', '<', '>', '-', '0'...'9', '{', '|', ':' => true,
else => false,
};
}
pub fn isTokenLine(rest: []const u8) bool {
const t = std.mem.trim(u8, rest, " \t");
if (!std.mem.startsWith(u8, t, "{{") or !std.mem.endsWith(u8, t, "}}")) return false;
if (std.mem.indexOf(u8, t[2 .. t.len - 2], "}}") != null) return false;
return std.mem.startsWith(u8, t, "{{c:") or std.mem.startsWith(u8, t, "{{/c}}") or std.mem.startsWith(u8, t, "{{partial:");
}
pub fn atxLen(rest: []const u8) ?usize {
var n: usize = 0;
while (n < rest.len and rest[n] == '#') n += 1;
if (n == 0 or n > 6) return null;
if (n == rest.len) return n;
if (!isSpaceTab(rest[n])) return null;
var m = n;
while (m < rest.len and isSpaceTab(rest[m])) m += 1;
return m;
}
pub fn stripClosingHashes(body_in: []const u8) []const u8 {
var body = std.mem.trim(u8, body_in, " \t");
var only = true;
for (body) |ch| if (ch != '#') {
only = false;
};
if (only) return "";
var e = body.len;
while (e > 0 and body[e - 1] == '#') e -= 1;
if (e < body.len and e > 0 and isSpaceTab(body[e - 1])) body = std.mem.trimEnd(u8, body[0..e], " \t");
return body;
}
pub fn fenceLen(rest: []const u8) ?usize {
if (rest.len < 3 or (rest[0] != '`' and rest[0] != '~')) return null;
const ch = rest[0];
var n: usize = 0;
while (n < rest.len and rest[n] == ch) n += 1;
if (n < 3) return null;
if (ch == '`' and std.mem.indexOfScalar(u8, rest[n..], '`') != null) return null;
return n;
}
pub fn isThematic(rest: []const u8) bool {
if (rest.len == 0) return false;
const ch = rest[0];
if (ch != '*' and ch != '-' and ch != '_') return false;
var n: usize = 0;
for (rest) |c| {
if (c == ch) {
n += 1;
} else if (!isSpaceTab(c)) return false;
}
return n >= 3;
}
pub fn isSetextLine(rest: []const u8) bool {
if (rest.len == 0 or (rest[0] != '=' and rest[0] != '-')) return false;
var i: usize = 0;
while (i < rest.len and rest[i] == rest[0]) i += 1;
return std.mem.trim(u8, rest[i..], " \t").len == 0;
}
pub fn listsMatch(x: nd.ListData, y: nd.ListData) bool {
return x.ordered == y.ordered and x.delim == y.delim and x.bullet == y.bullet;
}
pub fn startsWithIgnoreCase(s: []const u8, w: []const u8) bool {
return s.len >= w.len and std.ascii.eqlIgnoreCase(s[0..w.len], w);
}
pub const T1 = [_][]const u8{ "script", "pre", "textarea", "style" };
pub const T6 = [_][]const u8{ "address", "article", "aside", "base", "basefont", "blockquote", "body", "caption", "center", "col", "colgroup", "dd", "details", "dialog", "dir", "div", "dl", "dt", "fieldset", "figcaption", "figure", "footer", "form", "frame", "frameset", "h1", "h2", "h3", "h4", "h5", "h6", "head", "header", "hr", "html", "iframe", "legend", "li", "link", "main", "menu", "menuitem", "nav", "noframes", "ol", "optgroup", "option", "p", "param", "search", "section", "summary", "table", "tbody", "td", "tfoot", "th", "thead", "title", "tr", "track", "ul" };
pub fn htmlOpen(t: u8, s: []const u8) bool {
switch (t) {
1 => {
for (T1) |w| if (s.len > w.len and startsWithIgnoreCase(s[1..], w)) {
const after = 1 + w.len;
if (after >= s.len or s[after] == ' ' or s[after] == '\t' or s[after] == '>') return true;
};
return false;
},
2 => return std.mem.startsWith(u8, s, "<!--"),
3 => return std.mem.startsWith(u8, s, "<?"),
4 => return s.len > 2 and std.mem.startsWith(u8, s, "<!") and std.ascii.isAlphabetic(s[2]),
5 => return std.mem.startsWith(u8, s, "<![CDATA["),
6 => {
var i: usize = 1;
if (i < s.len and s[i] == '/') i += 1;
var j = i;
while (j < s.len and std.ascii.isAlphanumeric(s[j])) j += 1;
if (j == i) return false;
const name = s[i..j];
var known = false;
for (T6) |w| if (std.ascii.eqlIgnoreCase(w, name)) {
known = true;
};
if (!known) return false;
if (j >= s.len or s[j] == ' ' or s[j] == '\t' or s[j] == '>') return true;
return s[j] == '/' and j + 1 < s.len and s[j + 1] == '>';
},
7 => {
const n = il.openTagLen(s) orelse il.closeTagLen(s) orelse return false;
return std.mem.trim(u8, s[n..], " \t").len == 0;
},
else => return false,
}
}
pub fn containsIgnoreCase(h: []const u8, n: []const u8) bool {
if (n.len > h.len) return false;
var i: usize = 0;
while (i + n.len <= h.len) : (i += 1) if (std.ascii.eqlIgnoreCase(h[i .. i + n.len], n)) return true;
return false;
}
pub fn htmlClose(t: u8, s: []const u8) bool {
return switch (t) {
1 => containsIgnoreCase(s, "</script>") or containsIgnoreCase(s, "</pre>") or containsIgnoreCase(s, "</textarea>") or containsIgnoreCase(s, "</style>"),
2 => std.mem.indexOf(u8, s, "-->") != null,
3 => std.mem.indexOf(u8, s, "?>") != null,
4 => std.mem.indexOfScalar(u8, s, '>') != null,
5 => std.mem.indexOf(u8, s, "]]>") != null,
else => false,
};
}
pub fn trimPipes(row: []const u8) []const u8 {
var r = std.mem.trim(u8, row, " \t");
if (r.len > 0 and r[0] == '|') r = r[1..];
if (r.len > 0 and r[r.len - 1] == '|' and !(r.len >= 2 and r[r.len - 2] == '\\')) r = r[0 .. r.len - 1];
return r;
}
pub fn countCells(row: []const u8) usize {
const r = trimPipes(row);
var n: usize = 1;
var i: usize = 0;
while (i < r.len) : (i += 1) {
if (r[i] == '\\') {
i += 1;
} else if (r[i] == '|') n += 1;
}
return n;
}
pub fn splitRow(a: std.mem.Allocator, row: []const u8, want: usize) ![]const []const u8 {
const r = trimPipes(row);
var cells: std.ArrayListUnmanaged([]const u8) = .empty;
var cur: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
while (i < r.len) : (i += 1) {
if (r[i] == '\\' and i + 1 < r.len and r[i + 1] == '|') {
try cur.append(a, '|');
i += 1;
} else if (r[i] == '|') {
try cells.append(a, std.mem.trim(u8, cur.items, " \t"));
cur = .empty;
} else try cur.append(a, r[i]);
}
try cells.append(a, std.mem.trim(u8, cur.items, " \t"));
while (cells.items.len < want) try cells.append(a, "");
if (cells.items.len > want) cells.items.len = want;
return cells.toOwnedSlice(a);
}
pub fn delimRow(a: std.mem.Allocator, rest: []const u8) !?[]const nd.Align {
const r = trimPipes(rest);
if (std.mem.indexOfScalar(u8, rest, '-') == null) return null;
var out: std.ArrayListUnmanaged(nd.Align) = .empty;
var it = std.mem.splitScalar(u8, r, '|');
while (it.next()) |raw| {
const c = std.mem.trim(u8, raw, " \t");
if (c.len == 0) return null;
const left = c[0] == ':';
const right = c[c.len - 1] == ':';
const mid = c[@intFromBool(left) .. c.len - @intFromBool(right and c.len > 1)];
if (mid.len == 0) return null;
for (mid) |ch| if (ch != '-') return null;
try out.append(a, if (left and right) .center else if (right) .right else if (left) .left else .none);
}
if (out.items.len == 0) return null;
if (out.items.len == 1 and std.mem.indexOfScalar(u8, rest, '|') == null) return null;
return try out.toOwnedSlice(a);
}
pub fn inlineAll(a: std.mem.Allocator, n: *Node, refs: *il.RefMap, opts: Opts) !void {
switch (n.kind) {
.paragraph, .heading => try il.parseInto(a, n, std.mem.trim(u8, n.content.items, " \t\r\n"), refs, .{ .tokens = opts.tokens }),
.table => {
var rows: std.ArrayListUnmanaged([]const *Node) = .empty;
for (n.cells.items) |row| {
var cs: std.ArrayListUnmanaged(*Node) = .empty;
for (row) |cell| {
const holder = try Node.new(a, .paragraph);
try il.parseInto(a, holder, cell, refs, .{ .tokens = opts.tokens });
try cs.append(a, holder);
}
try rows.append(a, try cs.toOwnedSlice(a));
}
n.cell_nodes = try rows.toOwnedSlice(a);
},
else => {
var ch = n.first;
while (ch) |c| : (ch = c.next) try inlineAll(a, c, refs, opts);
},
}
}
pub fn parse(a: std.mem.Allocator, text: []const u8, opts: Opts) !*Node {
const doc = try Node.new(a, .document);
doc.line_start = 1;
const refs = try a.create(il.RefMap);
refs.* = .empty;
var p = P{ .a = a, .opts = opts, .doc = doc, .tip = doc, .oldtip = doc, .last_matched = doc, .refs = refs };
const src = if (std.mem.indexOfScalar(u8, text, 0) != null) try std.mem.replaceOwned(u8, a, text, "\x00", "\u{FFFD}") else text;
var lines: std.ArrayListUnmanaged([]const u8) = .empty;
var i: usize = 0;
var start: usize = 0;
while (i < src.len) : (i += 1) {
if (src[i] == '\n' or src[i] == '\r') {
try lines.append(a, src[start..i]);
if (src[i] == '\r' and i + 1 < src.len and src[i + 1] == '\n') i += 1;
start = i + 1;
}
}
if (start < src.len) try lines.append(a, src[start..]);
for (lines.items) |ln| try p.incorporate(ln);
while (true) {
const t = p.tip;
try p.finalize(t, lines.items.len);
if (t == doc) break;
}
try inlineAll(a, doc, refs, opts);
return doc;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
