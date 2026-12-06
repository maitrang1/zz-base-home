// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Undo mojibake: UTF-8 bytes that were read as Latin-1 / Windows-1252 and saved again as text
// Flo: lead char + continuation chars > map each back to its byte > must be one valid UTF-8 char of an allowed range > replace
// I/O: code points (caller) > new code points (arena owned) + count of fixed sequences
// ===================================================================
const std = @import("std");
const CF = .{ .cp12 = [_]u21{ 0x20AC, 0x81, 0x201A, 0x192, 0x201E, 0x2026, 0x2020, 0x2021, 0x2C6, 0x2030, 0x160, 0x2039, 0x152, 0x8D, 0x17D, 0x8F, 0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x2DC, 0x2122, 0x161, 0x203A, 0x153, 0x9D, 0x17E, 0x178 } };
fn byteOf(cpz: u21) ?u8 { if (cpz < 0x100) return @intCast(cpz); for (CF.cp12, 0..) |item, idx| { if (item == cpz) return @intCast(0x80 + idx); } return null; }
fn allowed(cpz: u21) bool { return cpz == 0xA0 or (cpz >= 0xC0 and cpz <= 0x24F) or (cpz >= 0x300 and cpz <= 0x36F) or (cpz >= 0x1E00 and cpz <= 0x1EFF) or (cpz >= 0x2000 and cpz <= 0x206F) or cpz == 0x20AB or (cpz >= 0x1F000 and cpz <= 0x1FAFF); }
fn needOf(byt: u8) usize { if (byt >= 0xC2 and byt <= 0xDF) return 1; if (byt >= 0xE0 and byt <= 0xEF) return 2; if (byt >= 0xF0 and byt <= 0xF4) return 3; return 0; }
fn seqAt(src: []const u21, idx: usize) ?struct { cpz: u21, used: usize } { const lead = byteOf(src[idx]) orelse return null; const need = needOf(lead); if (need == 0 or idx + need >= src.len) return null; var buf: [4]u8 = undefined; buf[0] = lead; var kkk: usize = 1; while (kkk <= need) : (kkk += 1) { const byt = byteOf(src[idx + kkk]) orelse return null; if (byt < 0x80 or byt > 0xBF) return null; buf[kkk] = byt; } const cpz = std.unicode.utf8Decode(buf[0 .. need + 1]) catch return null; if (!allowed(cpz)) return null; return .{ .cpz = cpz, .used = need + 1 }; }
pub fn mojbFix(allo: std.mem.Allocator, src: []const u21, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; var idx: usize = 0; while (idx < src.len) { if (src[idx] >= 0xC2 and src[idx] < 0x100) { if (seqAt(src, idx)) |hit| { try outp.append(allo, hit.cpz); idx += hit.used; cnt.* += 1; continue; } } try outp.append(allo, src[idx]); idx += 1; } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
