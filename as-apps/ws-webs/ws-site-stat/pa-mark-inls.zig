// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Markdown inline parser state machine
// Flo: scan subject > per special char: handler adds nodes, delimiters, brackets > ] resolves links (inline or reference) > processEmphasis pairs * and _ runs > children of the block
// I/O: arena, block node, subject text, link reference map, Opts > inline child nodes on the block; also reference definitions, HTML tag scanners, unescape helpers
// ===================================================================
pub const std = @import("std");
const zhome = @import("pa-mark-inli.zig");
const Node = zhome.Node;
const RefMap = zhome.RefMap;
const Opts = zhome.Opts;
const Delim = zhome.Delim;
const Bracket = zhome.Bracket;
const isPunct = zhome.isPunct;
const isWs = zhome.isWs;
const isUniWs = zhome.isUniWs;
const isUniPunct = zhome.isUniPunct;
const decodeAt = zhome.decodeAt;
const decodeBefore = zhome.decodeBefore;
const htmlTagLen = zhome.htmlTagLen;
const entityAt = zhome.entityAt;
const unescapeString = zhome.unescapeString;
const normalizeUri = zhome.normalizeUri;
const normalizeLabel = zhome.normalizeLabel;
const processEmphasis = zhome.processEmphasis;
pub const S = struct {
a: std.mem.Allocator,
subj: []const u8,
pos: usize = 0,
refs: *RefMap,
delims: ?*Delim = null,
brackets: ?*Bracket = null,
opts: Opts,
pub fn peek(s: *S) u8 {
return if (s.pos < s.subj.len) s.subj[s.pos] else 0;
}
pub fn text(s: *S, lit: []const u8) !*Node {
const n = try Node.new(s.a, .text);
n.literal = lit;
return n;
}
pub fn spnl(s: *S) void {
while (s.pos < s.subj.len and s.subj[s.pos] == ' ') s.pos += 1;
if (s.pos < s.subj.len and s.subj[s.pos] == '\n') {
s.pos += 1;
while (s.pos < s.subj.len and s.subj[s.pos] == ' ') s.pos += 1;
}
}
pub fn special(s: *S, c: u8) bool {
return switch (c) {
'\n', '`', '[', ']', '\\', '!', '<', '&', '*', '_' => true,
'{' => s.opts.tokens,
else => false,
};
}
pub fn parseOne(s: *S, block: *Node) !void {
const c = s.peek();
switch (c) {
'\n' => try s.newline(block),
'\\' => try s.backslash(block),
'`' => try s.backticks(block),
'*', '_' => try s.delim(c, block),
'[' => {
const n = try s.text("[");
block.appendChild(n);
try s.addBracket(n, s.pos, false);
s.pos += 1;
},
'!' => {
if (s.pos + 1 < s.subj.len and s.subj[s.pos + 1] == '[') {
const n = try s.text("![");
block.appendChild(n);
try s.addBracket(n, s.pos + 1, true);
s.pos += 2;
} else {
block.appendChild(try s.text("!"));
s.pos += 1;
}
},
']' => try s.closeBracket(block),
'<' => {
if (!try s.autolink(block)) {
if (htmlTagLen(s.subj[s.pos..])) |n| {
const h = try Node.new(s.a, .html_inline);
h.literal = s.subj[s.pos .. s.pos + n];
block.appendChild(h);
s.pos += n;
} else {
block.appendChild(try s.text("<"));
s.pos += 1;
}
}
},
'&' => {
var b: [8]u8 = undefined;
if (entityAt(&b, s.subj[s.pos..])) |e| {
block.appendChild(try s.text(try s.a.dupe(u8, e.text)));
s.pos += e.used;
} else {
block.appendChild(try s.text("&"));
s.pos += 1;
}
},
'{' => {
if (s.pos + 1 < s.subj.len and s.subj[s.pos + 1] == '{') {
if (std.mem.indexOfPos(u8, s.subj, s.pos + 2, "}}")) |e| {
if (std.mem.indexOfScalar(u8, s.subj[s.pos..e], '\n') == null) {
const t = try Node.new(s.a, .token_inline);
t.literal = s.subj[s.pos .. e + 2];
block.appendChild(t);
s.pos = e + 2;
return;
}
}
block.appendChild(try s.text("{{"));
s.pos += 2;
return;
}
block.appendChild(try s.text("{"));
s.pos += 1;
},
else => {
const start = s.pos;
while (s.pos < s.subj.len and !s.special(s.subj[s.pos])) s.pos += 1;
block.appendChild(try s.text(s.subj[start..s.pos]));
},
}
}
pub fn newline(s: *S, block: *Node) !void {
s.pos += 1;
var hard = false;
if (block.last) |l| {
if (l.kind == .text and l.literal.len > 0 and l.literal[l.literal.len - 1] == ' ') {
hard = l.literal.len >= 2 and l.literal[l.literal.len - 2] == ' ';
l.literal = std.mem.trimEnd(u8, l.literal, " ");
}
}
block.appendChild(try Node.new(s.a, if (hard) .linebreak else .softbreak));
while (s.pos < s.subj.len and s.subj[s.pos] == ' ') s.pos += 1;
}
pub fn backslash(s: *S, block: *Node) !void {
s.pos += 1;
const c = s.peek();
if (c == '\n') {
s.pos += 1;
block.appendChild(try Node.new(s.a, .linebreak));
while (s.pos < s.subj.len and s.subj[s.pos] == ' ') s.pos += 1;
} else if (s.pos < s.subj.len and isPunct(c)) {
const t = try s.text(s.subj[s.pos .. s.pos + 1]);
if (c == '{' and s.opts.tokens) t.literal = "&#123;" else if (c == '}' and s.opts.tokens) t.literal = "&#125;";
if (s.opts.tokens and (c == '{' or c == '}')) t.kind = .html_inline;
block.appendChild(t);
s.pos += 1;
} else block.appendChild(try s.text("\\"));
}
pub fn backticks(s: *S, block: *Node) !void {
const start = s.pos;
while (s.pos < s.subj.len and s.subj[s.pos] == '`') s.pos += 1;
const ticks = s.pos - start;
const after = s.pos;
var i = after;
while (i < s.subj.len) {
if (s.subj[i] != '`') {
i += 1;
continue;
}
const run_start = i;
while (i < s.subj.len and s.subj[i] == '`') i += 1;
if (i - run_start == ticks) {
const raw = s.subj[after..run_start];
const lit = try s.a.dupe(u8, raw);
std.mem.replaceScalar(u8, lit, '\n', ' ');
var l: []const u8 = lit;
if (l.len >= 2 and l[0] == ' ' and l[l.len - 1] == ' ' and std.mem.indexOfNone(u8, l, " ") != null) l = l[1 .. l.len - 1];
const n = try Node.new(s.a, .code);
n.literal = l;
block.appendChild(n);
s.pos = i;
return;
}
}
s.pos = after;
block.appendChild(try s.text(s.subj[start..after]));
}
pub fn delim(s: *S, cc: u8, block: *Node) !void {
const start = s.pos;
while (s.pos < s.subj.len and s.subj[s.pos] == cc) s.pos += 1;
const num = s.pos - start;
const before = decodeBefore(s.subj, start);
const after: u21 = if (s.pos >= s.subj.len) '\n' else decodeAt(s.subj, s.pos);
const aw = isUniWs(after);
const ap = isUniPunct(after);
const bw = isUniWs(before);
const bp = isUniPunct(before);
const left = !aw and (!ap or bw or bp);
const right = !bw and (!bp or aw or ap);
var can_open = left;
var can_close = right;
if (cc == '_') {
can_open = left and (!right or bp);
can_close = right and (!left or ap);
}
const n = try s.text(s.subj[start..s.pos]);
block.appendChild(n);
if (can_open or can_close) {
const d = try s.a.create(Delim);
d.* = .{ .cc = cc, .num = num, .orig = num, .node = n, .prev = s.delims, .next = null, .can_open = can_open, .can_close = can_close };
if (d.prev) |p| p.next = d;
s.delims = d;
}
}
pub fn addBracket(s: *S, n: *Node, index: usize, image: bool) !void {
if (s.brackets) |b| b.bracket_after = true;
const b = try s.a.create(Bracket);
b.* = .{ .node = n, .prev = s.brackets, .prev_delim = s.delims, .index = index, .image = image };
s.brackets = b;
}
pub fn autolink(s: *S, block: *Node) !bool {
const rest = s.subj[s.pos..];
const close = std.mem.indexOfScalar(u8, rest, '>') orelse return false;
const body = rest[1..close];
if (body.len == 0) return false;
var is_uri = false;
if (std.ascii.isAlphabetic(body[0])) {
var j: usize = 1;
while (j < body.len and (std.ascii.isAlphanumeric(body[j]) or body[j] == '+' or body[j] == '.' or body[j] == '-')) j += 1;
if (j >= 2 and j <= 32 and j < body.len and body[j] == ':') {
is_uri = true;
for (body[j + 1 ..]) |ch| if (ch <= 0x20 or ch == '<' or ch == '>') {
is_uri = false;
};
}
}
var is_mail = false;
if (!is_uri) if (std.mem.indexOfScalar(u8, body, '@')) |at| {
is_mail = at > 0 and at + 1 < body.len;
for (body[0..at]) |ch| if (!(std.ascii.isAlphanumeric(ch) or std.mem.indexOfScalar(u8, ".!#$%&'*+/=?^_`{|}~-", ch) != null)) {
is_mail = false;
};
var labs = std.mem.splitScalar(u8, body[at + 1 ..], '.');
while (labs.next()) |lab| {
if (lab.len == 0 or lab.len > 63 or lab[0] == '-' or lab[lab.len - 1] == '-') is_mail = false;
for (lab) |ch| if (!(std.ascii.isAlphanumeric(ch) or ch == '-')) {
is_mail = false;
};
}
};
if (!is_uri and !is_mail) return false;
const link = try Node.new(s.a, .link);
link.dest = try normalizeUri(s.a, if (is_mail) try std.mem.concat(s.a, u8, &.{ "mailto:", body }) else body, false);
link.appendChild(try s.text(body));
block.appendChild(link);
s.pos += close + 1;
return true;
}
pub fn linkDest(s: *S) !?[]const u8 {
if (s.peek() == '<') {
var i = s.pos + 1;
while (i < s.subj.len) : (i += 1) {
const c = s.subj[i];
if (c == '\\' and i + 1 < s.subj.len) {
i += 1;
continue;
}
if (c == '>') {
const raw = s.subj[s.pos + 1 .. i];
s.pos = i + 1;
return try normalizeUri(s.a, try unescapeString(s.a, raw), s.opts.tokens);
}
if (c == '<' or c == '\n') return null;
}
return null;
}
const start = s.pos;
var parens: usize = 0;
while (s.pos < s.subj.len) {
const c = s.subj[s.pos];
if (c == '\\' and s.pos + 1 < s.subj.len and isPunct(s.subj[s.pos + 1])) {
s.pos += 2;
} else if (c == '(') {
s.pos += 1;
parens += 1;
} else if (c == ')') {
if (parens < 1) break;
s.pos += 1;
parens -= 1;
} else if (c <= 0x20) {
break;
} else s.pos += 1;
}
if (s.pos == start and s.peek() != ')') return null;
if (parens != 0) return null;
return try normalizeUri(s.a, try unescapeString(s.a, s.subj[start..s.pos]), s.opts.tokens);
}
pub fn linkTitle(s: *S) !?[]const u8 {
const open = s.peek();
const close: u8 = switch (open) {
'"' => '"',
'\'' => '\'',
'(' => ')',
else => return null,
};
var i = s.pos + 1;
while (i < s.subj.len) : (i += 1) {
const c = s.subj[i];
if (c == '\\' and i + 1 < s.subj.len) {
i += 1;
continue;
}
if (c == close) {
const raw = s.subj[s.pos + 1 .. i];
s.pos = i + 1;
return try unescapeString(s.a, raw);
}
if (open == '(' and c == '(') return null;
}
return null;
}
pub fn linkLabel(s: *S) usize {
if (s.peek() != '[') return 0;
const start = s.pos;
var i = s.pos + 1;
while (i < s.subj.len) : (i += 1) {
if (i - start > 1000) return 0;
const c = s.subj[i];
if (c == '\\' and i + 1 < s.subj.len) {
i += 1;
continue;
}
if (c == '[') return 0;
if (c == ']') {
s.pos = i + 1;
return i + 1 - start;
}
}
return 0;
}
pub fn closeBracket(s: *S, block: *Node) !void {
s.pos += 1;
const startpos = s.pos;
const opener = s.brackets orelse {
block.appendChild(try s.text("]"));
return;
};
if (!opener.active) {
block.appendChild(try s.text("]"));
s.brackets = opener.prev;
return;
}
var matched = false;
var dest: []const u8 = "";
var title: []const u8 = "";
const savepos = s.pos;
if (s.peek() == '(') {
s.pos += 1;
s.spnl();
if (try s.linkDest()) |d| {
dest = d;
const before_title = s.pos;
s.spnl();
var t: ?[]const u8 = null;
if (s.pos > before_title and isWs(s.subj[s.pos - 1])) t = try s.linkTitle();
if (t == null) {} else title = t.?;
s.spnl();
if (s.peek() == ')') {
s.pos += 1;
matched = true;
}
}
if (!matched) s.pos = savepos;
}
if (!matched) {
const before_label = s.pos;
const n = s.linkLabel();
var label: ?[]const u8 = null;
if (n > 2) {
label = s.subj[before_label .. before_label + n];
} else if (!opener.bracket_after) {
label = s.subj[opener.index..startpos];
}
if (n == 0) s.pos = savepos;
if (label) |l| {
const key = try normalizeLabel(s.a, l[1 .. l.len - 1]);
if (s.refs.get(key)) |r| {
dest = r.dest;
title = r.title;
matched = true;
}
}
}
if (!matched) {
s.brackets = opener.prev;
s.pos = startpos;
block.appendChild(try s.text("]"));
return;
}
const node = try Node.new(s.a, if (opener.image) .image else .link);
node.dest = dest;
node.title = title;
var tmp = opener.node.next;
while (tmp) |t| {
const nx = t.next;
node.appendChild(t);
tmp = nx;
}
block.appendChild(node);
try processEmphasis(s, opener.prev_delim);
s.brackets = opener.prev;
opener.node.unlink();
if (!opener.image) {
var o = s.brackets;
while (o) |b| : (o = b.prev) {
if (!b.image) b.active = false;
}
}
}
pub fn removeDelim(s: *S, d: *Delim) void {
if (d.prev) |p| p.next = d.next;
if (d.next) |n| {
n.prev = d.prev;
} else s.delims = d.prev;
}
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
