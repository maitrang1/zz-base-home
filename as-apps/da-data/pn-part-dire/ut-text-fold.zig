// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Lower case for search: Latin letters with marks, Vietnamese included
// Flo: walk UTF-8 > map each capital > write it back in the same bytes
// I/O: UTF-8 bytes (changed in place) > same length, lower case
// ===================================================================
const std = @import("std");
// Every pair below has the same UTF-8 length, so the text never moves. Anything else stays as it is.
fn lowz(code: u21) u21 { return switch (code) { 'A'...'Z', 0xC0...0xD6, 0xD8...0xDE => code + 32, 0x100...0x12F, 0x132...0x137, 0x14A...0x177, 0x1E00...0x1E95, 0x1EA0...0x1EFF => code | 1, 0x139...0x148 => code + (code & 1), 0x1A0, 0x1AF => code + 1, else => code }; }
pub fn foldz(text: []u8) void { var indx: usize = 0; while (indx < text.len) { const lenz = std.unicode.utf8ByteSequenceLength(text[indx]) catch 1; if (indx + lenz > text.len) return; const slot = text[indx..][0..lenz]; indx += lenz; const code = std.unicode.utf8Decode(slot) catch continue; const lowr = lowz(code); if (lowr != code) _ = std.unicode.utf8Encode(lowr, slot) catch continue; } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
