// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Markdown inline parser: emphasis, links, images, code
// Flo: scan subject > per special char: handler adds nodes, delimiters, brackets > ] resolves links (inline or reference) > processEmphasis pairs * and _ runs > children of the block
// I/O: arena, block node, subject text, link reference map, Opts > inline child nodes on the block; also reference definitions, HTML tag scanners, unescape helpers
// ===================================================================
pub const std = @import("std");
pub const nd = @import("pa-mark-node.zig");
pub const ent = @import("pa-mark-enti.zig");
pub const Node = nd.Node;
pub const Ref = struct { dest: []const u8, title: []const u8 };
pub const RefMap = std.StringHashMapUnmanaged(Ref);
pub const Opts = struct { tokens: bool = false };
pub const Delim = struct { cc: u8, num: usize, orig: usize, node: *Node, prev: ?*Delim, next: ?*Delim, can_open: bool, can_close: bool };
pub const Bracket = struct { node: *Node, prev: ?*Bracket, prev_delim: ?*Delim, index: usize, image: bool, active: bool = true, bracket_after: bool = false };
pub fn isPunct(c: u8) bool {
return switch (c) {
'!'...'/', ':'...'@', '['...'`', '{'...'~' => true,
else => false,
};
}
pub fn isWs(c: u8) bool {
return c == ' ' or c == '\t' or c == '\n' or c == 0x0b or c == 0x0c or c == '\r';
}
pub fn isUniWs(cp: u21) bool {
return switch (cp) {
' ', '\t', '\n', 0x0c, '\r', 0xa0, 0x1680, 0x2000...0x200a, 0x202f, 0x205f, 0x3000 => true,
else => false,
};
}
pub fn isUniPunct(cp: u21) bool {
if (cp < 0x80) return isPunct(@intCast(cp));
return switch (cp) {
0xa1...0xa9, 0xab...0xac, 0xae...0xb1, 0xb4, 0xb6...0xb8, 0xbb, 0xbf, 0xd7, 0xf7 => true,
0x2010...0x2027, 0x2030...0x205e, 0x20a0...0x20c0, 0x2100...0x214f, 0x2190...0x23ff, 0x2500...0x27bf, 0x2900...0x2bff => true,
0x3001...0x3003, 0x3008...0x3011, 0x3014...0x301f, 0xfe10...0xfe19, 0xfe30...0xfe4f, 0xff01...0xff0f, 0xff1a...0xff20, 0xff3b...0xff40, 0xff5b...0xff65 => true,
else => false,
};
}
pub fn decodeAt(s: []const u8, i: usize) u21 {
const n = std.unicode.utf8ByteSequenceLength(s[i]) catch return 0xfffd;
if (i + n > s.len) return 0xfffd;
return std.unicode.utf8Decode(s[i .. i + n]) catch 0xfffd;
}
pub fn decodeBefore(s: []const u8, i: usize) u21 {
if (i == 0) return '\n';
var j = i - 1;
while (j > 0 and (s[j] & 0xc0) == 0x80 and i - j < 4) j -= 1;
return decodeAt(s, j);
}
pub fn tagName(s: []const u8, i: usize) usize {
if (i >= s.len or !std.ascii.isAlphabetic(s[i])) return i;
var j = i + 1;
while (j < s.len and (std.ascii.isAlphanumeric(s[j]) or s[j] == '-')) j += 1;
return j;
}
pub fn skipWs(s: []const u8, i: usize) usize {
var j = i;
while (j < s.len and isWs(s[j])) j += 1;
return j;
}
pub fn openTagLen(s: []const u8) ?usize {
if (s.len < 2 or s[0] != '<') return null;
var i = tagName(s, 1);
if (i == 1) return null;
while (true) {
const ws_end = skipWs(s, i);
if (ws_end == i) break;
if (ws_end >= s.len or !(std.ascii.isAlphabetic(s[ws_end]) or s[ws_end] == '_' or s[ws_end] == ':')) break;
var j = ws_end + 1;
while (j < s.len and (std.ascii.isAlphanumeric(s[j]) or s[j] == '_' or s[j] == ':' or s[j] == '.' or s[j] == '-')) j += 1;
i = j;
const eq = skipWs(s, j);
if (eq < s.len and s[eq] == '=') {
const v = skipWs(s, eq + 1);
if (v < s.len and (s[v] == '"' or s[v] == '\'')) {
if (std.mem.indexOfScalarPos(u8, s, v + 1, s[v])) |close| i = close + 1;
} else {
var k = v;
while (k < s.len and !(s[k] <= 0x20 or s[k] == '"' or s[k] == '\'' or s[k] == '=' or s[k] == '<' or s[k] == '>' or s[k] == '`')) k += 1;
if (k > v) i = k;
}
}
}
i = skipWs(s, i);
if (i < s.len and s[i] == '/') i += 1;
if (i < s.len and s[i] == '>') return i + 1;
return null;
}
pub fn closeTagLen(s: []const u8) ?usize {
if (s.len < 3 or s[0] != '<' or s[1] != '/') return null;
const i = tagName(s, 2);
if (i == 2) return null;
const j = skipWs(s, i);
if (j < s.len and s[j] == '>') return j + 1;
return null;
}
pub fn htmlTagLen(s: []const u8) ?usize {
if (openTagLen(s)) |n| return n;
if (closeTagLen(s)) |n| return n;
if (std.mem.startsWith(u8, s, "<!-->")) return 5;
if (std.mem.startsWith(u8, s, "<!--->")) return 6;
if (std.mem.startsWith(u8, s, "<!--")) {
if (std.mem.indexOfPos(u8, s, 4, "-->")) |e| return e + 3;
return null;
}
if (std.mem.startsWith(u8, s, "<?")) {
if (std.mem.indexOfPos(u8, s, 2, "?>")) |e| return e + 2;
return null;
}
if (std.mem.startsWith(u8, s, "<![CDATA[")) {
if (std.mem.indexOfPos(u8, s, 9, "]]>")) |e| return e + 3;
return null;
}
if (s.len > 2 and std.mem.startsWith(u8, s, "<!") and std.ascii.isAlphabetic(s[2])) {
if (std.mem.indexOfScalarPos(u8, s, 2, '>')) |e| return e + 1;
return null;
}
return null;
}
pub fn entityAt(buf: *[8]u8, s: []const u8) ?struct { used: usize, text: []const u8 } {
if (s.len < 3 or s[0] != '&') return null;
const semi = std.mem.indexOfScalarPos(u8, s, 1, ';') orelse return null;
const body = s[1..semi];
var cp: u21 = 0;
var cp2: u21 = 0;
if (body.len >= 2 and body[0] == '#') {
const hex = body[1] == 'x' or body[1] == 'X';
const digits = if (hex) body[2..] else body[1..];
if (digits.len == 0 or digits.len > (if (hex) @as(usize, 6) else 7)) return null;
for (digits) |ch| if (!(if (hex) std.ascii.isHex(ch) else std.ascii.isDigit(ch))) return null;
const v = std.fmt.parseInt(u32, digits, if (hex) 16 else 10) catch return null;
cp = if (v == 0 or v > 0x10ffff or (v >= 0xd800 and v <= 0xdfff)) 0xfffd else @intCast(v);
} else {
if (body.len < 2 or body.len > 32 or !std.ascii.isAlphabetic(body[0])) return null;
for (body) |ch| if (!std.ascii.isAlphanumeric(ch)) return null;
const e = ent.lookup(body) orelse return null;
cp = e.a;
cp2 = e.b;
}
var n = std.unicode.utf8Encode(cp, buf[0..4]) catch return null;
if (cp2 != 0) n += std.unicode.utf8Encode(cp2, buf[n..8]) catch 0;
return .{ .used = semi + 1, .text = buf[0..n] };
}
pub fn unescapeString(a: std.mem.Allocator, s: []const u8) ![]const u8 {
if (std.mem.indexOfAny(u8, s, "\\&") == null) return s;
var out: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
while (i < s.len) {
if (s[i] == '\\' and i + 1 < s.len and isPunct(s[i + 1])) {
try out.append(a, s[i + 1]);
i += 2;
continue;
}
if (s[i] == '&') {
var b: [8]u8 = undefined;
if (entityAt(&b, s[i..])) |e| {
try out.appendSlice(a, e.text);
i += e.used;
continue;
}
}
try out.append(a, s[i]);
i += 1;
}
return out.toOwnedSlice(a);
}
pub const URL_KEEP = ";/?:@&=+$,-_.!~*'()#";
pub fn normalizeUri(a: std.mem.Allocator, s: []const u8, tokens: bool) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
while (i < s.len) {
const c = s[i];
if (tokens and c == '{' and i + 1 < s.len and s[i + 1] == '{') {
if (std.mem.indexOfPos(u8, s, i + 2, "}}")) |e| {
try out.appendSlice(a, s[i .. e + 2]);
i = e + 2;
continue;
}
}
if (c == '%' and i + 2 < s.len and std.ascii.isHex(s[i + 1]) and std.ascii.isHex(s[i + 2])) {
try out.appendSlice(a, s[i .. i + 3]);
i += 3;
continue;
}
if (std.ascii.isAlphanumeric(c) or std.mem.indexOfScalar(u8, URL_KEEP, c) != null) {
try out.append(a, c);
} else {
try out.print(a, "%{X:0>2}", .{c});
}
i += 1;
}
return out.toOwnedSlice(a);
}
pub fn normalizeLabel(a: std.mem.Allocator, raw: []const u8) ![]const u8 {
const inner = std.mem.trim(u8, raw, " \t\r\n");
var out: std.ArrayListUnmanaged(u8) = .empty;
var ws = false;
var i: usize = 0;
while (i < inner.len) {
const c = inner[i];
if (isWs(c)) {
ws = true;
i += 1;
continue;
}
if (ws) try out.append(a, ' ');
ws = false;
if (c < 0x80) {
try out.append(a, std.ascii.toLower(c));
i += 1;
continue;
}
const n = std.unicode.utf8ByteSequenceLength(c) catch 1;
const cp = decodeAt(inner, i);
var b: [4]u8 = undefined;
const folded = foldCp(cp);
if (folded == 0xdf) {
try out.appendSlice(a, "ss");
} else {
const m = std.unicode.utf8Encode(folded, &b) catch 0;
try out.appendSlice(a, b[0..m]);
}
i += @min(n, inner.len - i);
}
return out.toOwnedSlice(a);
}
pub fn foldCp(cp: u21) u21 {
return switch (cp) {
0xc0...0xd6, 0xd8...0xde => cp + 32,
0x100...0x17f => if (cp % 2 == 0 and cp != 0x130 and cp != 0x138) cp + 1 else cp,
0x391...0x3a1, 0x3a3...0x3ab => cp + 32,
0x3c2 => 0x3c3,
0x410...0x42f => cp + 32,
0x400...0x40f => cp + 80,
0x1e9e => 0xdf,
0x1ea0...0x1ef9 => if (cp % 2 == 0) cp + 1 else cp,
else => cp,
};
}
pub const zinls1 = @import("pa-mark-inls.zig");
pub const zemph2 = @import("pa-mark-emph.zig");
pub const S = zinls1.S;
pub const processEmphasis = zemph2.processEmphasis;
pub const parseInto = zemph2.parseInto;
pub const parseReference = zemph2.parseReference;
pub const atLineEnd = zemph2.atLineEnd;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
