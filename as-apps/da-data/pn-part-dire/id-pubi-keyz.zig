// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Public partner ID: pa_ + 32 random base32 + 1 check char; the partner folder name aNNN/bNNN/cNNN (3 levels, 000-999)
// Flo: draw 160 random bits > 32 chars > check char (33 symbols sum to 0 in GF(32)) > 36 char id; parse checks all of it | foldNums: exact pattern > 3 numbers or null | foldOkay: valid name | foldText: 3 numbers > name
// I/O: Io random (caller) > 36 byte id; id or folder text > bool valid; 3 numbers < 1000 > 14 byte folder name
// ===================================================================
const std = @import("std");
pub const CF = .{ .pref = "pa_", .alph = "0123456789abcdefghjkmnpqrstvwxyz", .body = 32, .tota = 36, .poly = 0x25, .bits = 5, .fold = 14 };
pub const Pubi = [CF.tota]u8;
fn mulA(valu: u8) u8 { const shif: u8 = valu << 1; return if (shif & 32 != 0) (shif ^ CF.poly) & 31 else shif; }
const WEIZ: [CF.body]u8 = blk: { var arrz: [CF.body]u8 = undefined; var curr: u8 = 1; for (&arrz) |*slot| { slot.* = curr; curr = mulA(curr); } break :blk arrz; };
const LUTZ: [256]u8 = blk: { var arrz: [256]u8 = @splat(255); for (CF.alph, 0..) |chrz, indx| arrz[chrz] = @intCast(indx); break :blk arrz; };
pub fn gfMulz(left: u8, righ: u8) u8 { var resu: u8 = 0; var xxxx = left; var yyyy = righ; while (yyyy != 0) : (yyyy >>= 1) { if (yyyy & 1 != 0) resu ^= xxxx; xxxx = mulA(xxxx); } return resu; }
pub fn weiz(indx: usize) u8 { return WEIZ[indx]; }
pub fn chekCalc(valz: *const [CF.body]u8) u8 { var sumz: u8 = 0; for (valz, 0..) |valu, indx| sumz ^= gfMulz(WEIZ[indx], valu); return gfMulz(sumz, WEIZ[30]); }
pub fn pubiMake(iozz: std.Io) Pubi { var rndz: [21]u8 = @splat(0); iozz.random(rndz[0..20]); var valz: [CF.body]u8 = undefined; var outp: Pubi = undefined; @memcpy(outp[0..CF.pref.len], CF.pref); for (0..CF.body) |indx| { const posz = indx * CF.bits; const byte = posz / 8; const offz: u4 = @intCast(posz % 8); const word: u16 = (@as(u16, rndz[byte]) << 8) | rndz[byte + 1]; valz[indx] = @intCast((word >> (16 - 5 - offz)) & 31); outp[CF.pref.len + indx] = CF.alph[valz[indx]]; } outp[CF.tota - 1] = CF.alph[chekCalc(&valz)]; return outp; }
pub fn pubiOkay(text: []const u8) bool { if (text.len != CF.tota or !std.mem.startsWith(u8, text, CF.pref)) return false; var valz: [CF.body]u8 = undefined; for (0..CF.body) |indx| { const valu = LUTZ[text[CF.pref.len + indx]]; if (valu == 255) return false; valz[indx] = valu; } const chek = LUTZ[text[CF.tota - 1]]; return chek != 255 and chek == chekCalc(&valz); }
pub fn foldNums(text: []const u8) ?[3]u16 { if (text.len != CF.fold or text[4] != '/' or text[9] != '/') return null; var outp: [3]u16 = undefined; for (0..3) |lvlz| { const base = lvlz * 5; if (text[base] != 'a' + @as(u8, @intCast(lvlz))) return null; var valu: u16 = 0; for (text[base + 1 .. base + 4]) |chrz| { if (chrz < '0' or chrz > '9') return null; valu = valu * 10 + (chrz - '0'); } outp[lvlz] = valu; } return outp; }
pub fn foldOkay(text: []const u8) bool { return foldNums(text) != null; }
pub fn foldText(nums: [3]u16) [CF.fold]u8 { var outp: [CF.fold]u8 = undefined; _ = std.fmt.bufPrint(&outp, "a{d:0>3}/b{d:0>3}/c{d:0>3}", .{ nums[0], nums[1], nums[2] }) catch unreachable; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
