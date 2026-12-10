// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The Markdown document tree shared by parser and writer
// Flo: new(kind) > appendChild / insertAfter / unlink > walk
// I/O: arena, node kind > *Node
// ===================================================================
pub const std = @import("std");
pub const Kind = enum {
document,
block_quote,
list,
item,
paragraph,
heading,
thematic_break,
code_block,
html_block,
table,
token_block,
text,
softbreak,
linebreak,
code,
emph,
strong,
link,
image,
html_inline,
token_inline,
};
pub const ListData = struct { ordered: bool = false, bullet: u8 = 0, start: u32 = 1, delim: u8 = 0, padding: usize = 0, marker_offset: usize = 0, tight: bool = true };
pub const Align = enum { none, left, center, right };
pub const Node = struct {
kind: Kind,
parent: ?*Node = null,
first: ?*Node = null,
last: ?*Node = null,
next: ?*Node = null,
prev: ?*Node = null,
open: bool = true,
line_start: usize = 0,
line_end: usize = 0,
content: std.ArrayListUnmanaged(u8) = .empty,
literal: []const u8 = "",
level: u8 = 0,
list: ListData = .{},
fenced: bool = false,
fence_char: u8 = 0,
fence_len: usize = 0,
fence_offset: usize = 0,
info: []const u8 = "",
html_type: u8 = 0,
dest: []const u8 = "",
title: []const u8 = "",
aligns: []const Align = &.{},
cells: std.ArrayListUnmanaged([]const []const u8) = .empty,
cell_nodes: []const []const *Node = &.{},
pub fn new(a: std.mem.Allocator, kind: Kind) !*Node {
const n = try a.create(Node);
n.* = .{ .kind = kind };
return n;
}
pub fn appendChild(self: *Node, child: *Node) void {
child.unlink();
child.parent = self;
if (self.last) |l| {
l.next = child;
child.prev = l;
self.last = child;
} else {
self.first = child;
self.last = child;
}
}
pub fn insertAfter(self: *Node, sib: *Node) void {
sib.unlink();
sib.next = self.next;
if (sib.next) |n| n.prev = sib;
sib.prev = self;
self.next = sib;
sib.parent = self.parent;
if (sib.next == null) {
if (sib.parent) |p| p.last = sib;
}
}
pub fn unlink(self: *Node) void {
if (self.prev) |p| {
p.next = self.next;
} else if (self.parent) |par| {
par.first = self.next;
}
if (self.next) |n| {
n.prev = self.prev;
} else if (self.parent) |par| {
par.last = self.prev;
}
self.parent = null;
self.next = null;
self.prev = null;
}
pub fn isContainer(self: *const Node) bool {
return switch (self.kind) {
.document, .block_quote, .list, .item, .paragraph, .heading, .emph, .strong, .link, .image, .table => true,
else => false,
};
}
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
