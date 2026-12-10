// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Expand teencode and chat abbreviations (ko > không) word by word
// Flo: split into words > skip words with digits (350k, 2tr) > lower-case lookup > guarded words skip after a number > model words (cx) skip before a number or after mazda > copy the case > replace
// I/O: code points + Dict (caller) > new code points (arena owned) + count of replaced words
// ===================================================================
const std = @import("std"); const viet = @import("ec-viet-tabl.zig"); const utf8 = @import("ec-utf8-code.zig"); const dicz = @import("st-teen-dict.zig"); const urlz = @import("ut-text-urlz.zig");
fn isWord(cpz: u21) bool { return viet.isLett(cpz) or viet.isDigt(cpz); }
fn prevNumb(src: []const u21, start: usize) bool { var pos = start; while (pos > 0 and src[pos - 1] == ' ') pos -= 1; return pos > 0 and viet.isDigt(src[pos - 1]); }
// a digit follows, after spaces or hyphens: CX-5, cx 5
fn nextNumb(src: []const u21, end: usize) bool { var pos = end; while (pos < src.len and (src[pos] == ' ' or src[pos] == '-')) pos += 1; return pos > end and pos < src.len and viet.isDigt(src[pos]); }
// the word before (past spaces, _, - and #) is "mazda", any case: Mazda_cx, #Mazda cx
fn prevMazda(src: []const u21, start: usize) bool { var pos = start; while (pos > 0 and (src[pos - 1] == ' ' or src[pos - 1] == '_' or src[pos - 1] == '-' or src[pos - 1] == '#')) pos -= 1; if (pos < 5) return false; const want = "mazda"; for (want, 0..) |chr, ix| { if (viet.lowzOf(src[pos - 5 + ix]) != chr) return false; } return pos == 5 or !viet.isLett(src[pos - 6]); }
fn caseCopy(allo: std.mem.Allocator, word: []const u21, full: []const u21) ![]u21 { const outp = try allo.dupe(u21, full); if (outp.len == 0 or !viet.isUppr(word[0])) return outp; var allu = word.len > 1; for (word) |cpz| { if (!viet.isUppr(cpz)) allu = false; } if (allu) { for (outp) |*item| item.* = viet.upzzOf(item.*); } else outp[0] = viet.upzzOf(outp[0]); return outp; }
pub fn teenFix(allo: std.mem.Allocator, src: []const u21, dict: *const dicz.Dict, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; var memo: urlz.Memo = .{}; try outp.ensureTotalCapacity(allo, src.len); var idx: usize = 0; while (idx < src.len) { if (!isWord(src[idx])) { try outp.append(allo, src[idx]); idx += 1; continue; } const wrds = idx; var hasd = false; while (idx < src.len and isWord(src[idx])) { if (viet.isDigt(src[idx])) hasd = true; idx += 1; } const word = src[wrds..idx]; if (hasd or word.len > 16 or urlz.urlAt(&memo, src, wrds)) { try outp.appendSlice(allo, word); continue; }
var low: [16]u21 = undefined; for (word, 0..) |cpz, kkk| low[kkk] = viet.lowzOf(cpz); const keyz = try utf8.encode(allo, low[0..word.len]); const hit = dict.get(keyz) orelse { try outp.appendSlice(allo, word); continue; }; if ((hit.guard and prevNumb(src, wrds)) or (hit.modl and (nextNumb(src, idx) or prevMazda(src, wrds)))) { try outp.appendSlice(allo, word); continue; }
var badz: u32 = 0; const full = try utf8.decode(allo, hit.full, true, &badz); try outp.appendSlice(allo, try caseCopy(allo, word, full)); cnt.* += 1; } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
