// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Markdown block parser line-start methods
// Flo: split lines > per line: continue open blocks > try block starts > lazy paragraph or add text > finalize all > link reference defs > inline-parse paragraphs, headings, cells
// I/O: arena, Markdown text, Opts > *Node document tree (inlines parsed)
// ===================================================================
pub const std = @import("std");
pub const nd = @import("pa-mark-node.zig");
pub const il = @import("pa-mark-inli.zig");
const zhome = @import("pa-mark-pars.zig");
const Node = zhome.Node;
const CF = zhome.CF;
const P = zhome.P;
const isSpaceTab = zhome.isSpaceTab;
const isTokenLine = zhome.isTokenLine;
const atxLen = zhome.atxLen;
const stripClosingHashes = zhome.stripClosingHashes;
const fenceLen = zhome.fenceLen;
const isThematic = zhome.isThematic;
const isSetextLine = zhome.isSetextLine;
const listsMatch = zhome.listsMatch;
const htmlOpen = zhome.htmlOpen;
const countCells = zhome.countCells;
const splitRow = zhome.splitRow;
const delimRow = zhome.delimRow;
pub fn cont(p: *P, c: *Node) !u8 {
switch (c.kind) {
.document, .list => return 0,
.block_quote => {
if (!p.indented and p.peekAt(p.next_nonspace) == '>') {
p.advanceNextNonspace();
p.advanceOffset(1, false);
if (isSpaceTab(p.peekAt(p.offset))) p.advanceOffset(1, true);
return 0;
}
return 1;
},
.item => {
if (p.blank) {
if (c.first == null) return 1;
p.advanceNextNonspace();
} else if (p.indent >= c.list.marker_offset + c.list.padding) {
p.advanceOffset(c.list.marker_offset + c.list.padding, true);
} else return 1;
return 0;
},
.heading, .thematic_break, .token_block => return 1,
.code_block => {
if (c.fenced) {
if (p.indent <= 3 and p.peekAt(p.next_nonspace) == c.fence_char) {
const rest = p.line[p.next_nonspace..];
var n: usize = 0;
while (n < rest.len and rest[n] == c.fence_char) n += 1;
if (n >= c.fence_len and std.mem.trim(u8, rest[n..], " \t").len == 0) {
p.last_line_len = p.line.len;
try p.finalize(c, p.line_no);
return 2;
}
}
var i = c.fence_offset;
while (i > 0 and isSpaceTab(p.peekAt(p.offset))) : (i -= 1) p.advanceOffset(1, true);
} else {
if (p.indent >= CF.code_indent) {
p.advanceOffset(CF.code_indent, true);
} else if (p.blank) {
p.advanceNextNonspace();
} else return 1;
}
return 0;
},
.html_block => return if (p.blank and (c.html_type == 6 or c.html_type == 7)) 1 else 0,
.paragraph => return if (p.blank) 1 else 0,
.table => {
if (p.blank) return 1;
if (!p.indented) {
const rest = p.line[p.next_nonspace..];
if (rest.len > 0 and (rest[0] == '>' or atxLen(rest) != null or fenceLen(rest) != null or isThematic(rest))) return 1;
}
return 0;
},
else => return 1,
}
}
pub fn tryStarts(p: *P, container: *Node) !u8 {
const rest = p.line[p.next_nonspace..];
if (p.opts.tokens and !p.indented and isTokenLine(rest)) {
try p.closeUnmatched();
const n = try p.addChild(.token_block);
n.literal = std.mem.trim(u8, rest, " \t");
p.advanceOffset(p.line.len - p.offset, false);
return 2;
}
if (p.opts.tables and !p.indented and container.kind == .paragraph and std.mem.count(u8, container.content.items, "\n") == 1) {
if (delimRow(p.a, rest) catch null) |aligns| {
const head = try splitRow(p.a, std.mem.trimEnd(u8, container.content.items, "\n"), aligns.len);
if (countCells(std.mem.trimEnd(u8, container.content.items, "\n")) == aligns.len) {
try p.closeUnmatched();
container.kind = .table;
container.aligns = aligns;
try container.cells.append(p.a, head);
p.advanceOffset(p.line.len - p.offset, false);
return 2;
}
}
}
if (!p.indented and p.peekAt(p.next_nonspace) == '>') {
p.advanceNextNonspace();
p.advanceOffset(1, false);
if (isSpaceTab(p.peekAt(p.offset))) p.advanceOffset(1, true);
try p.closeUnmatched();
_ = try p.addChild(.block_quote);
return 1;
}
if (!p.indented) if (atxLen(rest)) |ml| {
p.advanceNextNonspace();
p.advanceOffset(ml, false);
try p.closeUnmatched();
const h = try p.addChild(.heading);
var lvl: u8 = 0;
while (lvl < rest.len and rest[lvl] == '#') lvl += 1;
h.level = lvl;
const body = if (p.offset < p.line.len) p.line[p.offset..] else "";
try h.content.appendSlice(p.a, stripClosingHashes(body));
p.advanceOffset(p.line.len - p.offset, false);
return 2;
};
if (!p.indented) if (fenceLen(rest)) |fl| {
try p.closeUnmatched();
const cb = try p.addChild(.code_block);
cb.fenced = true;
cb.fence_len = fl;
cb.fence_char = rest[0];
cb.fence_offset = p.indent;
p.advanceNextNonspace();
p.advanceOffset(fl, false);
return 2;
};
if (!p.indented and p.peekAt(p.next_nonspace) == '<') {
var t: u8 = 1;
while (t <= 7) : (t += 1) {
if (htmlOpen(t, rest) and (t < 7 or (container.kind != .paragraph and !(!p.all_closed and !p.blank and p.tip.kind == .paragraph)))) {
try p.closeUnmatched();
const hb = try p.addChild(.html_block);
hb.html_type = t;
return 2;
}
}
}
if (!p.indented and container.kind == .paragraph and isSetextLine(rest)) {
try p.closeUnmatched();
var s: []const u8 = container.content.items;
while (s.len > 0 and s[0] == '[') {
const used = il.parseReference(p.a, s, p.refs) catch 0;
if (used == 0) break;
s = s[used..];
}
if (s.len > 0) {
const h = try Node.new(p.a, .heading);
h.line_start = container.line_start;
h.level = if (rest[0] == '=') 1 else 2;
try h.content.appendSlice(p.a, s);
container.insertAfter(h);
container.unlink();
p.tip = h;
p.advanceOffset(p.line.len - p.offset, false);
return 2;
}
container.content.items = @constCast(s);
container.content.capacity = s.len;
}
if (!p.indented and isThematic(rest)) {
try p.closeUnmatched();
_ = try p.addChild(.thematic_break);
p.advanceOffset(p.line.len - p.offset, false);
return 2;
}
if (!p.indented or container.kind == .list) {
if (p.listMarker(container)) |data| {
try p.closeUnmatched();
if (p.tip.kind != .list or !listsMatch(p.tip.list, data)) {
const l = try p.addChild(.list);
l.list = data;
}
const it = try p.addChild(.item);
it.list = data;
return 1;
}
}
if (p.indented and p.tip.kind != .paragraph and !p.blank) {
p.advanceOffset(CF.code_indent, true);
try p.closeUnmatched();
_ = try p.addChild(.code_block);
return 2;
}
return 0;
}
pub fn listMarker(p: *P, container: *Node) ?nd.ListData {
if (p.indent >= 4) return null;
const rest = p.line[p.next_nonspace..];
var data = nd.ListData{ .marker_offset = p.indent };
var mlen: usize = 0;
if (rest.len > 0 and (rest[0] == '*' or rest[0] == '+' or rest[0] == '-')) {
data.bullet = rest[0];
mlen = 1;
} else {
var d: usize = 0;
while (d < rest.len and d < 9 and rest[d] >= '0' and rest[d] <= '9') d += 1;
if (d == 0 or d >= rest.len or (rest[d] != '.' and rest[d] != ')')) return null;
const start = std.fmt.parseInt(u32, rest[0..d], 10) catch return null;
if (container.kind == .paragraph and start != 1) return null;
data.ordered = true;
data.start = start;
data.delim = rest[d];
mlen = d + 1;
}
const nextc = if (mlen < rest.len) rest[mlen] else 0;
if (!(nextc == 0 or nextc == ' ' or nextc == '\t')) return null;
if (container.kind == .paragraph and std.mem.trim(u8, rest[mlen..], " \t").len == 0) return null;
p.advanceNextNonspace();
p.advanceOffset(mlen, true);
const sp_col = p.column;
const sp_off = p.offset;
while (true) {
p.advanceOffset(1, true);
if (!(p.column - sp_col < 5 and isSpaceTab(p.peekAt(p.offset)))) break;
}
const blank_item = p.offset >= p.line.len;
const spaces = p.column - sp_col;
if (spaces >= 5 or spaces < 1 or blank_item) {
data.padding = mlen + 1;
p.column = sp_col;
p.offset = sp_off;
if (isSpaceTab(p.peekAt(p.offset))) p.advanceOffset(1, true);
} else data.padding = mlen + spaces;
return data;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
