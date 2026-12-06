// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Squeeze stretched letters (đẹpppp, quáaaa) and repeated punctuation (!!!!!!, ?????)
// Flo: same base letter run >= min_run > one letter (the one with a tone if any) > punctuation run > max_punc copies
// I/O: code points (caller) > new code points (arena owned) + counts
// ===================================================================
const std = @import("std"); const viet = @import("ec-viet-tabl.zig"); const urlz = @import("ut-text-urlz.zig");
fn isPunc(cpz: u21) bool { return switch (cpz) { '!', '?', '.', ',', '~', '-', '_', '*', '=', '+', '#', ';', ':', '^', 0x2026 => true, else => false }; }
fn romaN(run: []const u21) bool { return run.len == 3 and (run[0] == 'I' or run[0] == 'X') and run[1] == run[0] and run[2] == run[0]; }
pub fn streFix(allo: std.mem.Allocator, src: []const u21, minz: u32, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; var memo: urlz.Memo = .{}; try outp.ensureTotalCapacity(allo, src.len); var idx: usize = 0; while (idx < src.len) { const key = viet.baseKey(src[idx]); if (key == 0 or minz == 0) { try outp.append(allo, src[idx]); idx += 1; continue; } var end = idx + 1; while (end < src.len and viet.baseKey(src[end]) == key) end += 1; if (end - idx < minz or romaN(src[idx..end]) or urlz.urlAt(&memo, src, idx)) { try outp.appendSlice(allo, src[idx..end]); idx = end; continue; } var pick = src[idx]; if (viet.toneOf(pick) == 0) { for (src[idx..end]) |item| { if (viet.toneOf(item) != 0) { pick = item; break; } } } try outp.append(allo, pick); cnt.* += 1; idx = end; } return outp.items; }
pub fn puncFix(allo: std.mem.Allocator, src: []const u21, maxz: u32, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; var memo: urlz.Memo = .{}; try outp.ensureTotalCapacity(allo, src.len); var idx: usize = 0; while (idx < src.len) { if (!isPunc(src[idx]) or maxz == 0) { try outp.append(allo, src[idx]); idx += 1; continue; } var end = idx + 1; while (end < src.len and src[end] == src[idx]) end += 1; const lenz = end - idx; const keep = if (urlz.urlAt(&memo, src, idx)) lenz else @min(lenz, maxz); var kkk: usize = 0; while (kkk < keep) : (kkk += 1) try outp.append(allo, src[idx]); if (lenz > keep) cnt.* += 1; idx = end; } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
