// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Char cleanup (full-width, odd spaces, zero-width, controls, line ends) and space cleanup (runs, trims, blank lines)
// Flo: charFix: map or drop each code point > spacFix: split lines > squeeze spaces > trim > cap blank lines
// I/O: code points (caller) > new code points (arena owned) + counts of edits
// ===================================================================
const std = @import("std");
fn isSpac(cpz: u21) bool { return cpz == 0xA0 or cpz == 0x1680 or (cpz >= 0x2000 and cpz <= 0x200A) or cpz == 0x202F or cpz == 0x205F or cpz == 0x3000; }
fn isDrop(cpz: u21) bool { return cpz == 0xAD or cpz == 0x200B or cpz == 0x200C or cpz == 0x200E or cpz == 0x200F or cpz == 0x2060 or cpz == 0xFEFF or (cpz >= 0x202A and cpz <= 0x202E) or (cpz >= 0x2066 and cpz <= 0x2069); }
pub fn charFix(allo: std.mem.Allocator, src: []const u21, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; try outp.ensureTotalCapacity(allo, src.len); for (src, 0..) |cpz, idx| {
if (cpz >= 0xFF01 and cpz <= 0xFF5E) { try outp.append(allo, cpz - 0xFEE0); cnt.* += 1; continue; }
if (isSpac(cpz)) { try outp.append(allo, ' '); cnt.* += 1; continue; }
if (isDrop(cpz)) { cnt.* += 1; continue; }
if (cpz == '\t') { try outp.append(allo, ' '); cnt.* += 1; continue; }
if (cpz == 0x2028 or cpz == 0x2029) { try outp.append(allo, '\n'); cnt.* += 1; continue; }
if (cpz == '\r') { cnt.* += 1; if (!(idx + 1 < src.len and src[idx + 1] == '\n')) try outp.append(allo, '\n'); continue; }
if ((cpz < 0x20 and cpz != '\n') or cpz == 0x7F or (cpz >= 0x80 and cpz <= 0x9F)) { cnt.* += 1; continue; }
try outp.append(allo, cpz); } return outp.items; }
pub fn spacFix(allo: std.mem.Allocator, src: []const u21, keep: u32, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; var curz: std.ArrayList(u21) = .empty; var blnk: u32 = 0; var wrote = false; const cap: u32 = @max(keep, 1); var iter = std.mem.splitScalar(u21, src, '\n');
while (iter.next()) |line| { curz.clearRetainingCapacity(); for (line) |cpz| { if (cpz == ' ' and (curz.items.len == 0 or curz.items[curz.items.len - 1] == ' ')) continue; try curz.append(allo, cpz); } if (curz.items.len > 0 and curz.items[curz.items.len - 1] == ' ') _ = curz.pop(); if (curz.items.len == 0) { blnk += 1; continue; } if (wrote) { var kkk: u32 = 0; while (kkk < @min(blnk + 1, cap)) : (kkk += 1) try outp.append(allo, '\n'); } try outp.appendSlice(allo, curz.items); wrote = true; blnk = 0; }
if (!std.mem.eql(u21, outp.items, src)) cnt.* += 1; return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
