// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Vietnamese letters: join base letter + combining marks into one letter (NFC), then put the tone mark in one house style
// Flo: compose: vowel + marks (circumflex, breve, horn, 5 tones) > precomposed letter > placeTone: open syllable oa/oe/uy gets the tone on the 1st (new: hòa) or 2nd (old: hoà) vowel
// I/O: code points (caller) > new code points (arena owned) + counts
// ===================================================================
const std = @import("std"); const viet = @import("ec-viet-tabl.zig");
pub const Styl = enum { none, new, old };
const Mark = struct { kind: u8, valz: u8 };
fn markOf(cpz: u21) ?Mark { return switch (cpz) { 0x301 => .{ .kind = 't', .valz = 1 }, 0x300 => .{ .kind = 't', .valz = 2 }, 0x309 => .{ .kind = 't', .valz = 3 }, 0x303 => .{ .kind = 't', .valz = 4 }, 0x323 => .{ .kind = 't', .valz = 5 }, 0x302 => .{ .kind = 'c', .valz = 0 }, 0x306 => .{ .kind = 'b', .valz = 0 }, 0x31B => .{ .kind = 'h', .valz = 0 }, else => null }; }
fn modApply(vowl: u8, kind: u8) ?u8 { return switch (kind) { 'c' => switch (vowl) { viet.V_A => viet.V_AA, viet.V_E => viet.V_EE, viet.V_O => viet.V_OO, else => null }, 'b' => if (vowl == viet.V_A) viet.V_AW else null, 'h' => switch (vowl) { viet.V_O => viet.V_OW, viet.V_U => viet.V_UW, else => null }, else => null }; }
pub fn compose(allo: std.mem.Allocator, src: []const u21, cnt: *u32) ![]u21 { var outp: std.ArrayList(u21) = .empty; try outp.ensureTotalCapacity(allo, src.len); var idx: usize = 0; while (idx < src.len) { const cpz = src[idx]; idx += 1; const pie = viet.decomp(cpz) orelse { try outp.append(allo, cpz); continue; }; var vowl = pie.vowl; var tone = pie.tone; var used: usize = 0;
while (idx < src.len) { const mrk = markOf(src[idx]) orelse break; if (mrk.kind == 't') { if (tone != 0) break; tone = mrk.valz; } else { vowl = modApply(vowl, mrk.kind) orelse break; } idx += 1; used += 1; }
if (used == 0) { try outp.append(allo, cpz); continue; } try outp.append(allo, viet.comp(vowl, pie.upzz, tone)); cnt.* += 1; } return outp.items; }
fn moveOne(cpz: u21, tone: u8) u21 { const pie = viet.decomp(cpz).?; return viet.comp(pie.vowl, pie.upzz, tone); }
pub fn placeTone(allo: std.mem.Allocator, src: []const u21, styl: Styl, cnt: *u32) ![]u21 { const outp = try allo.dupe(u21, src); if (styl == .none) return outp; var idx: usize = 0; while (idx < outp.len) { if (!viet.isLett(outp[idx])) { idx += 1; continue; } const wrds = idx; while (idx < outp.len and viet.isLett(outp[idx])) idx += 1; const wrde = idx; var cst = wrde; while (cst > wrds and viet.isVowl(outp[cst - 1])) cst -= 1; if (cst == wrde) continue;
if (cst > wrds) { const prev = viet.lowzOf(outp[cst - 1]); const firs = viet.decomp(outp[cst]).?.vowl; if (prev == 'q' and firs == viet.V_U) cst += 1 else if (prev == 'g' and firs == viet.V_I and wrde - cst > 1) cst += 1; } if (wrde - cst != 2) continue;
const p0 = viet.decomp(outp[cst]).?; const p1 = viet.decomp(outp[cst + 1]).?; const pair = (p0.vowl == viet.V_O and (p1.vowl == viet.V_A or p1.vowl == viet.V_E)) or (p0.vowl == viet.V_U and p1.vowl == viet.V_Y); if (!pair) continue;
if (styl == .new and p1.tone > 0 and p0.tone == 0) { outp[cst] = moveOne(outp[cst], p1.tone); outp[cst + 1] = moveOne(outp[cst + 1], 0); cnt.* += 1; } else if (styl == .old and p0.tone > 0 and p1.tone == 0) { outp[cst + 1] = moveOne(outp[cst + 1], p0.tone); outp[cst] = moveOne(outp[cst], 0); cnt.* += 1; } } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
