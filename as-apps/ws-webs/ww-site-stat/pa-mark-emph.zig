// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Markdown emphasis, reference and entry helpers
// Flo: scan subject > per special char: handler adds nodes, delimiters, brackets > ] resolves links (inline or reference) > processEmphasis pairs * and _ runs > children of the block
// I/O: arena, block node, subject text, link reference map, Opts > inline child nodes on the block; also reference definitions, HTML tag scanners, unescape helpers
// ===================================================================
pub const std = @import("std");
const zhome = @import("pa-mark-inli.zig");
const Node = zhome.Node;
const RefMap = zhome.RefMap;
const Opts = zhome.Opts;
const Delim = zhome.Delim;
const normalizeLabel = zhome.normalizeLabel;
const S = zhome.S;
pub fn processEmphasis(s: *S, bottom: ?*Delim) !void {
var openers_bottom: [14]?*Delim = undefined;
for (&openers_bottom) |*ob| ob.* = bottom;
var closer = s.delims;
while (closer) |c| {
if (c.prev == bottom) break;
closer = c.prev;
}
while (closer) |c| {
if (!c.can_close) {
closer = c.next;
continue;
}
const idx: usize = (if (c.cc == '_') @as(usize, 2) else 8) + (if (c.can_open) @as(usize, 3) else 0) + (c.orig % 3);
var opener = c.prev;
var found = false;
while (opener) |o| {
if (o == bottom or o == openers_bottom[idx]) break;
const odd = (c.can_open or o.can_close) and c.orig % 3 != 0 and (o.orig + c.orig) % 3 == 0;
if (o.cc == c.cc and o.can_open and !odd) {
found = true;
break;
}
opener = o.prev;
}
const old_closer = c;
if (!found) {
closer = c.next;
openers_bottom[idx] = old_closer.prev;
if (!old_closer.can_open) s.removeDelim(old_closer);
continue;
}
const o = opener.?;
const use: usize = if (c.num >= 2 and o.num >= 2) 2 else 1;
o.num -= use;
c.num -= use;
o.node.literal = o.node.literal[0 .. o.node.literal.len - use];
c.node.literal = c.node.literal[0 .. c.node.literal.len - use];
const emph = try Node.new(s.a, if (use == 1) .emph else .strong);
var tmp = o.node.next;
while (tmp) |t| {
if (t == c.node) break;
const nx = t.next;
emph.appendChild(t);
tmp = nx;
}
o.node.insertAfter(emph);
if (o.next != c) {
o.next = c;
c.prev = o;
}
if (o.num == 0) {
o.node.unlink();
s.removeDelim(o);
}
if (c.num == 0) {
c.node.unlink();
const nx = c.next;
s.removeDelim(c);
closer = nx;
}
}
while (s.delims) |d| {
if (d == bottom) break;
s.removeDelim(d);
}
}
pub fn parseInto(a: std.mem.Allocator, block: *Node, subject: []const u8, refs: *RefMap, opts: Opts) !void {
var s = S{ .a = a, .subj = subject, .refs = refs, .opts = opts };
while (s.pos < s.subj.len) try s.parseOne(block);
try processEmphasis(&s, null);
}
pub fn parseReference(a: std.mem.Allocator, src: []const u8, refs: *RefMap) !usize {
var s = S{ .a = a, .subj = src, .refs = refs, .opts = .{} };
const n = s.linkLabel();
if (n == 0) return 0;
const raw = src[0..n];
if (s.peek() != ':') return 0;
s.pos += 1;
s.spnl();
const dest = (try s.linkDest()) orelse return 0;
const before_title = s.pos;
s.spnl();
var title: ?[]const u8 = null;
if (s.pos != before_title) title = try s.linkTitle();
if (title == null) s.pos = before_title;
var at_end = atLineEnd(&s);
if (!at_end) {
if (title == null) return 0;
title = null;
s.pos = before_title;
at_end = atLineEnd(&s);
if (!at_end) return 0;
}
const key = try normalizeLabel(a, raw[1 .. raw.len - 1]);
if (key.len == 0) return 0;
if (!refs.contains(key)) try refs.put(a, key, .{ .dest = dest, .title = title orelse "" });
return s.pos;
}
pub fn atLineEnd(s: *S) bool {
var i = s.pos;
while (i < s.subj.len and (s.subj[i] == ' ' or s.subj[i] == '\t')) i += 1;
if (i >= s.subj.len) {
s.pos = i;
return true;
}
if (s.subj[i] == '\n') {
s.pos = i + 1;
return true;
}
return false;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
