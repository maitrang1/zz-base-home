// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Markdown block parser plus GFM tables
// Flo: split lines > per line: continue open blocks > try block starts > lazy paragraph or add text > finalize all > link reference defs > inline-parse paragraphs, headings, cells
// I/O: arena, Markdown text, Opts > *Node document tree (inlines parsed)
// ===================================================================
pub const std = @import("std");
pub const nd = @import("pa-mark-node.zig");
pub const il = @import("pa-mark-inli.zig");
pub const Node = nd.Node;
pub const CF = .{ .code_indent = @as(usize, 4) };
pub const Opts = struct { tables: bool = true, tokens: bool = false };
pub const P = struct {
a: std.mem.Allocator,
opts: Opts,
doc: *Node,
tip: *Node,
oldtip: *Node,
last_matched: *Node,
line: []const u8 = "",
line_no: usize = 0,
offset: usize = 0,
column: usize = 0,
next_nonspace: usize = 0,
next_nonspace_col: usize = 0,
indent: usize = 0,
indented: bool = false,
blank: bool = false,
partial_tab: bool = false,
all_closed: bool = true,
last_line_len: usize = 0,
refs: *il.RefMap,
pub fn peekAt(p: *P, i: usize) u8 {
return if (i < p.line.len) p.line[i] else 0;
}
pub fn findNextNonspace(p: *P) void {
var i = p.offset;
var cols = p.column;
while (i < p.line.len) {
const c = p.line[i];
if (c == ' ') {
i += 1;
cols += 1;
} else if (c == '\t') {
i += 1;
cols += 4 - (cols % 4);
} else break;
}
p.blank = i >= p.line.len;
p.next_nonspace = i;
p.next_nonspace_col = cols;
p.indent = cols - p.column;
p.indented = p.indent >= CF.code_indent;
}
pub fn advanceNextNonspace(p: *P) void {
p.offset = p.next_nonspace;
p.column = p.next_nonspace_col;
p.partial_tab = false;
}
pub fn advanceOffset(p: *P, count_in: usize, columns: bool) void {
var count = count_in;
while (count > 0 and p.offset < p.line.len) {
const c = p.line[p.offset];
if (c == '\t') {
const to_tab = 4 - (p.column % 4);
if (columns) {
p.partial_tab = to_tab > count;
const adv = if (to_tab > count) count else to_tab;
p.column += adv;
if (!p.partial_tab) p.offset += 1;
count -= adv;
} else {
p.partial_tab = false;
p.column += to_tab;
p.offset += 1;
count -= 1;
}
} else {
p.partial_tab = false;
p.offset += 1;
p.column += 1;
count -= 1;
}
}
}
pub fn addLine(p: *P) !void {
if (p.tip.kind == .table) return p.addTableRow();
if (p.partial_tab) {
p.offset += 1;
const to_tab = 4 - (p.column % 4);
try p.tip.content.appendNTimes(p.a, ' ', to_tab);
}
if (p.offset < p.line.len) try p.tip.content.appendSlice(p.a, p.line[p.offset..]);
try p.tip.content.append(p.a, '\n');
}
pub fn addTableRow(p: *P) !void {
const rest = if (p.offset < p.line.len) p.line[p.offset..] else "";
if (std.mem.trim(u8, rest, " \t").len == 0) return;
try p.tip.cells.append(p.a, try splitRow(p.a, rest, p.tip.aligns.len));
}
pub fn canContain(parent: nd.Kind, child: nd.Kind) bool {
return switch (parent) {
.document, .block_quote, .item => child != .item,
.list => child == .item,
else => false,
};
}
pub fn acceptsLines(k: nd.Kind) bool {
return k == .paragraph or k == .code_block or k == .html_block or k == .table;
}
pub fn addChild(p: *P, kind: nd.Kind) !*Node {
while (!canContain(p.tip.kind, kind)) try p.finalize(p.tip, p.line_no - 1);
const n = try Node.new(p.a, kind);
n.line_start = p.line_no;
p.tip.appendChild(n);
p.tip = n;
return n;
}
pub fn closeUnmatched(p: *P) !void {
if (p.all_closed) return;
while (p.oldtip != p.last_matched) {
const parent = p.oldtip.parent.?;
try p.finalize(p.oldtip, p.line_no - 1);
p.oldtip = parent;
}
p.all_closed = true;
}
pub fn finalize(p: *P, b: *Node, line_no: usize) !void {
const above = b.parent;
b.open = false;
b.line_end = line_no;
switch (b.kind) {
.paragraph => {
var s: []const u8 = b.content.items;
var had = false;
while (s.len > 0 and s[0] == '[') {
const used = il.parseReference(p.a, s, p.refs) catch 0;
if (used == 0) break;
s = s[used..];
had = true;
}
if (had) {
b.content.items = @constCast(s);
b.content.capacity = s.len;
if (std.mem.trim(u8, s, " \t\r\n").len == 0) b.unlink();
}
},
.code_block => {
const s = b.content.items;
if (b.fenced) {
const nl = std.mem.indexOfScalar(u8, s, '\n') orelse s.len;
b.info = try il.unescapeString(p.a, std.mem.trim(u8, s[0..nl], " \t"));
b.literal = if (nl < s.len) s[nl + 1 ..] else "";
} else {
var end = s.len;
while (true) {
const body = s[0..end];
const trimmed = std.mem.trimEnd(u8, body, "\n");
const last_nl = std.mem.lastIndexOfScalar(u8, trimmed, '\n');
const last_line = if (last_nl) |k| trimmed[k + 1 ..] else trimmed;
if (trimmed.len > 0 and std.mem.trim(u8, last_line, " \t").len == 0) {
end = if (last_nl) |k| k + 1 else 0;
} else {
end = trimmed.len;
break;
}
}
b.literal = try std.mem.concat(p.a, u8, &.{ s[0..end], "\n" });
}
},
.html_block => {
var s: []const u8 = b.content.items;
while (s.len > 0) {
const t = std.mem.trimEnd(u8, s, " ");
if (t.len > 0 and t[t.len - 1] == '\n') {
s = t[0 .. t.len - 1];
} else break;
}
b.literal = s;
},
.list => {
var item = b.first;
outer: while (item) |it| : (item = it.next) {
if (it.next != null and endsWithBlank(it)) {
b.list.tight = false;
break;
}
var sub = it.first;
while (sub) |s| : (sub = s.next) {
if (s.next != null and endsWithBlank(s)) {
b.list.tight = false;
break :outer;
}
}
}
if (b.last) |l| b.line_end = l.line_end;
},
.item => {
if (b.last) |l| b.line_end = l.line_end else b.line_end = b.line_start;
},
else => {},
}
p.tip = above orelse p.doc;
}
pub fn endsWithBlank(b: *Node) bool {
const nx = b.next orelse return false;
return b.line_end + 1 != nx.line_start;
}
pub const cont = zline1.cont;
pub const tryStarts = zline1.tryStarts;
pub const listMarker = zline1.listMarker;
pub fn incorporate(p: *P, ln: []const u8) !void {
var container = p.doc;
p.oldtip = p.tip;
p.offset = 0;
p.column = 0;
p.blank = false;
p.partial_tab = false;
p.line_no += 1;
p.line = ln;
var all_matched = true;
while (container.last) |lc| {
if (!lc.open) break;
container = lc;
p.findNextNonspace();
switch (try p.cont(container)) {
0 => {},
1 => all_matched = false,
else => return,
}
if (!all_matched) {
container = container.parent.?;
break;
}
}
p.all_closed = container == p.oldtip;
p.last_matched = container;
var matched_leaf = container.kind != .paragraph and acceptsLines(container.kind);
while (!matched_leaf) {
p.findNextNonspace();
if (!p.indented and !maybeSpecial(p.peekAt(p.next_nonspace))) {
p.advanceNextNonspace();
break;
}
const r = try p.tryStarts(container);
if (r == 0) {
p.advanceNextNonspace();
break;
}
container = p.tip;
if (r == 2) matched_leaf = true;
}
if (!p.all_closed and !p.blank and p.tip.kind == .paragraph) {
try p.addLine();
} else {
try p.closeUnmatched();
const t = container.kind;
if (t == .token_block) {
try p.finalize(container, p.line_no);
} else if (acceptsLines(t)) {
try p.addLine();
if (t == .html_block and container.html_type >= 1 and container.html_type <= 5 and htmlClose(container.html_type, p.line[@min(p.offset, p.line.len)..])) {
p.last_line_len = ln.len;
try p.finalize(container, p.line_no);
}
} else if (p.offset < ln.len and !p.blank) {
container = try p.addChild(.paragraph);
p.advanceNextNonspace();
try p.addLine();
}
}
p.last_line_len = ln.len;
}
};
pub const zline1 = @import("pa-mark-line.zig");
pub const zhelp2 = @import("pa-mark-help.zig");
pub const isSpaceTab = zhelp2.isSpaceTab;
pub const maybeSpecial = zhelp2.maybeSpecial;
pub const isTokenLine = zhelp2.isTokenLine;
pub const atxLen = zhelp2.atxLen;
pub const stripClosingHashes = zhelp2.stripClosingHashes;
pub const fenceLen = zhelp2.fenceLen;
pub const isThematic = zhelp2.isThematic;
pub const isSetextLine = zhelp2.isSetextLine;
pub const listsMatch = zhelp2.listsMatch;
pub const startsWithIgnoreCase = zhelp2.startsWithIgnoreCase;
pub const T1 = zhelp2.T1;
pub const T6 = zhelp2.T6;
pub const htmlOpen = zhelp2.htmlOpen;
pub const containsIgnoreCase = zhelp2.containsIgnoreCase;
pub const htmlClose = zhelp2.htmlClose;
pub const trimPipes = zhelp2.trimPipes;
pub const countCells = zhelp2.countCells;
pub const splitRow = zhelp2.splitRow;
pub const delimRow = zhelp2.delimRow;
pub const inlineAll = zhelp2.inlineAll;
pub const parse = zhelp2.parse;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
