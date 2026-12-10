// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Vietnamese letter table: split a letter into vowel + case + tone, and join it back
// Flo: comptime table 12 vowels x 6 tones x 2 cases > decomp(cp) > comp(vowel, upper, tone) > case + tone helpers
// I/O: code points (u21) > Piec or null; pure, no allocation
// ===================================================================
const std = @import("std");
const CF = .{ .lowz = "aáàảãạăắằẳẵặâấầẩẫậeéèẻẽẹêếềểễệiíìỉĩịoóòỏõọôốồổỗộơớờởỡợuúùủũụưứừửữựyýỳỷỹỵ", .upzz = "AÁÀẢÃẠĂẮẰẲẴẶÂẤẦẨẪẬEÉÈẺẼẸÊẾỀỂỄỆIÍÌỈĨỊOÓÒỎÕỌÔỐỒỔỖỘƠỚỜỞỠỢUÚÙỦŨỤƯỨỪỬỮỰYÝỲỶỸỴ" };
pub const Piec = struct { vowl: u8, upzz: bool, tone: u8 };
pub const V_A: u8 = 0; pub const V_AW: u8 = 1; pub const V_AA: u8 = 2; pub const V_E: u8 = 3; pub const V_EE: u8 = 4; pub const V_I: u8 = 5; pub const V_O: u8 = 6; pub const V_OO: u8 = 7; pub const V_OW: u8 = 8; pub const V_U: u8 = 9; pub const V_UW: u8 = 10; pub const V_Y: u8 = 11;
pub const D_LOW: u21 = 0x111; pub const D_UPP: u21 = 0x110;
fn tabl(comptime text: []const u8) [72]u21 { var outp: [72]u21 = undefined; var idx: usize = 0; var iter = std.unicode.Utf8View.initComptime(text).iterator(); while (iter.nextCodepoint()) |cpz| { outp[idx] = cpz; idx += 1; } return outp; }
const LOWZ = tabl(CF.lowz); const UPZZ = tabl(CF.upzz);
const LUTZ = blk: { @setEvalBranchQuota(10000); var tabz: [0x1EFA]u8 = @splat(0); for (LOWZ, 0..) |item, idx| tabz[item] = @intCast(idx + 1); for (UPZZ, 0..) |item, idx| tabz[item] = @intCast(idx + 73); break :blk tabz; };
pub fn decomp(cpz: u21) ?Piec { if (cpz > 0x1EF9) return null; const slot = LUTZ[cpz]; if (slot == 0) return null; const idx: usize = if (slot > 72) slot - 73 else slot - 1; return .{ .vowl = @intCast(idx / 6), .upzz = slot > 72, .tone = @intCast(idx % 6) }; }
pub fn comp(vowl: u8, upzz: bool, tone: u8) u21 { const idx = @as(usize, vowl) * 6 + tone; return if (upzz) UPZZ[idx] else LOWZ[idx]; }
pub fn isDstr(cpz: u21) bool { return cpz == D_LOW or cpz == D_UPP; }
pub fn isVowl(cpz: u21) bool { return decomp(cpz) != null; }
pub fn isLett(cpz: u21) bool { if (cpz < 0x80) return std.ascii.isAlphabetic(@intCast(cpz)); if (isDstr(cpz)) return true; if (decomp(cpz) != null) return true; return (cpz >= 0xC0 and cpz <= 0x24F and cpz != 0xD7 and cpz != 0xF7) or (cpz >= 0x1E00 and cpz <= 0x1EFF); }
pub fn isDigt(cpz: u21) bool { return cpz >= '0' and cpz <= '9'; }
pub fn lowzOf(cpz: u21) u21 { if (cpz < 0x80) return if (cpz >= 'A' and cpz <= 'Z') cpz + 32 else cpz; if (cpz == D_UPP) return D_LOW; if (decomp(cpz)) |pie| return comp(pie.vowl, false, pie.tone); if (cpz >= 0xC0 and cpz <= 0xDE and cpz != 0xD7) return cpz + 32; return cpz; }
pub fn upzzOf(cpz: u21) u21 { if (cpz < 0x80) return if (cpz >= 'a' and cpz <= 'z') cpz - 32 else cpz; if (cpz == D_LOW) return D_UPP; if (decomp(cpz)) |pie| return comp(pie.vowl, true, pie.tone); if (cpz >= 0xE0 and cpz <= 0xFE and cpz != 0xF7) return cpz - 32; return cpz; }
pub fn isUppr(cpz: u21) bool { return lowzOf(cpz) != cpz; }
pub fn baseKey(cpz: u21) u16 { if (decomp(cpz)) |pie| return 1 + pie.vowl; if (cpz < 0x80) return if (std.ascii.isAlphabetic(@intCast(cpz))) 100 + @as(u16, @intCast(lowzOf(cpz))) else 0; if (isDstr(cpz)) return 300; return 0; }
pub fn toneOf(cpz: u21) u8 { return if (decomp(cpz)) |pie| pie.tone else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
