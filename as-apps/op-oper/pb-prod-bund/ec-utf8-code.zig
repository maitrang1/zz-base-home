// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: UTF-8 bytes <-> code points, bad bytes counted (replaced with U+FFFD or dropped)
// Flo: walk bytes > valid sequence = one code point > bad byte = FFFD or drop + count > encode back
// I/O: bytes (caller) > []u21 (arena owned); []u21 > bytes (arena owned)
// ===================================================================
const std = @import("std");
pub const FFFD: u21 = 0xFFFD;
pub fn decode(allo: std.mem.Allocator, byte: []const u8, keep: bool, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; try outp.ensureTotalCapacity(allo, byte.len); var idx: usize = 0; if (byte.len >= 3 and byte[0] == 0xEF and byte[1] == 0xBB and byte[2] == 0xBF) idx = 3; while (idx < byte.len) { const lenz = std.unicode.utf8ByteSequenceLength(byte[idx]) catch { cnt.* += 1; if (keep) try outp.append(allo, FFFD); idx += 1; continue; }; if (idx + lenz > byte.len) { cnt.* += 1; if (keep) try outp.append(allo, FFFD); idx += 1; continue; } const cpz = std.unicode.utf8Decode(byte[idx .. idx + lenz]) catch { cnt.* += 1; if (keep) try outp.append(allo, FFFD); idx += 1; continue; }; try outp.append(allo, cpz); idx += lenz; } return outp.items; }
pub fn encode(allo: std.mem.Allocator, src: []const u21) ![]u8 { var outp: std.ArrayList(u8) = .empty; try outp.ensureTotalCapacity(allo, src.len); for (src) |cpz| { var buf: [4]u8 = undefined; const lenz = std.unicode.utf8Encode(cpz, &buf) catch continue; try outp.appendSlice(allo, buf[0..lenz]); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
