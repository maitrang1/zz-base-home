// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Turn words into plain URL slugs
// Flo: decode UTF-8 > fold code point (Latin-1, Latin Extended-A, Vietnamese U+1EA0..1EF9, combining marks dropped) > lowercase ASCII > dashes between words
// I/O: arena, text > slug text (may be empty)
// ===================================================================
pub const std = @import("std");
pub const LATIN1 = "AAAAAAACEEEEIIIIDNOOOOO/OUUUUYTsaaaaaaaceeeeiiiidnooooo/ouuuuyty";
pub const EXT_A = "AaAaAaCcCcCcCcDdDdEeEeEeEeEeGgGgGgGgHhHhIiIiIiIiIiJjJjKkkLlLlLlLlLlNnNnNnnNnOoOoOoOoRrRrRrSsSsSsSsTtTtTtUuUuUuUuUuUuWwYyYZzZzZzs";
pub fn foldCp(cp: u21) u8 {
return switch (cp) {
0xc0...0xff => LATIN1[cp - 0xc0],
0x100...0x17f => EXT_A[cp - 0x100],
0x1a0, 0x1a1 => 'o',
0x1af, 0x1b0 => 'u',
0x300...0x36f => 0,
0x1ea0...0x1eb7 => 'a',
0x1eb8...0x1ec7 => 'e',
0x1ec8...0x1ecb => 'i',
0x1ecc...0x1ee3 => 'o',
0x1ee4...0x1ef1 => 'u',
0x1ef2...0x1ef9 => 'y',
else => 255,
};
}
pub fn slug(a: std.mem.Allocator, text: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
var dash = false;
var i: usize = 0;
while (i < text.len) {
const c = text[i];
if (c < 0x80) {
i += 1;
if (std.ascii.isAlphanumeric(c)) {
if (dash and out.items.len > 0) try out.append(a, '-');
dash = false;
try out.append(a, std.ascii.toLower(c));
} else dash = true;
continue;
}
const n = std.unicode.utf8ByteSequenceLength(c) catch 1;
const end = @min(text.len, i + n);
const cp = std.unicode.utf8Decode(text[i..end]) catch 0xfffd;
const f = foldCp(cp);
if (f == 0) {
i = end;
continue;
}
if (dash and out.items.len > 0) try out.append(a, '-');
dash = false;
if (f == 255) {
try out.appendSlice(a, text[i..end]);
} else if (std.ascii.isAlphabetic(f)) {
try out.append(a, std.ascii.toLower(f));
} else dash = true;
i = end;
}
return out.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
