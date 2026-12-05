// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Public partner ID: pa_ + 32 random base32 + 1 check char; random folder name (4 chars, same alphabet)
// Flo: draw 160 random bits > 32 chars > check char (33 symbols sum to 0 in GF(32)) > 36 char id; parse checks all of it | foldMake: 4 random chars | foldOkay: 4 chars (or 2, old files), all in the alphabet
// I/O: Io random (caller) > 36 byte id or 4 byte folder name; id or folder text > bool valid
// ===================================================================
const std = @import("std");
pub const CF = .{ .pref = "pa_", .alph = "0123456789abcdefghjkmnpqrstvwxyz", .body = 32, .tota = 36, .poly = 0x25, .bits = 5, .fold = 4, .fold_old = 2 };
pub const Pubi = [CF.tota]u8;
fn mulA(valu: u8) u8 { const shif: u8 = valu << 1; return if (shif & 32 != 0) (shif ^ CF.poly) & 31 else shif; }
const WEIZ: [CF.body]u8 = blk: { var arrz: [CF.body]u8 = undefined; var curr: u8 = 1; for (&arrz) |*slot| { slot.* = curr; curr = mulA(curr); } break :blk arrz; };
const LUTZ: [256]u8 = blk: { var arrz: [256]u8 = @splat(255); for (CF.alph, 0..) |chrz, indx| arrz[chrz] = @intCast(indx); break :blk arrz; };
pub fn gfMulz(left: u8, righ: u8) u8 { var resu: u8 = 0; var xxxx = left; var yyyy = righ; while (yyyy != 0) : (yyyy >>= 1) { if (yyyy & 1 != 0) resu ^= xxxx; xxxx = mulA(xxxx); } return resu; }
pub fn weiz(indx: usize) u8 { return WEIZ[indx]; }
pub fn chekCalc(valz: *const [CF.body]u8) u8 { var sumz: u8 = 0; for (valz, 0..) |valu, indx| sumz ^= gfMulz(WEIZ[indx], valu); return gfMulz(sumz, WEIZ[30]); }
pub fn pubiMake(iozz: std.Io) Pubi { var rndz: [21]u8 = @splat(0); iozz.random(rndz[0..20]); var valz: [CF.body]u8 = undefined; var outp: Pubi = undefined; @memcpy(outp[0..CF.pref.len], CF.pref); for (0..CF.body) |indx| { const posz = indx * CF.bits; const byte = posz / 8; const offz: u4 = @intCast(posz % 8); const word: u16 = (@as(u16, rndz[byte]) << 8) | rndz[byte + 1]; valz[indx] = @intCast((word >> (16 - 5 - offz)) & 31); outp[CF.pref.len + indx] = CF.alph[valz[indx]]; } outp[CF.tota - 1] = CF.alph[chekCalc(&valz)]; return outp; }
pub fn pubiOkay(text: []const u8) bool { if (text.len != CF.tota or !std.mem.startsWith(u8, text, CF.pref)) return false; var valz: [CF.body]u8 = undefined; for (0..CF.body) |indx| { const valu = LUTZ[text[CF.pref.len + indx]]; if (valu == 255) return false; valz[indx] = valu; } const chek = LUTZ[text[CF.tota - 1]]; return chek != 255 and chek == chekCalc(&valz); }
pub fn foldMake(iozz: std.Io) [CF.fold]u8 { var rndz: [CF.fold]u8 = undefined; iozz.random(&rndz); var outp: [CF.fold]u8 = undefined; for (&outp, rndz) |*slot, byte| slot.* = CF.alph[byte & 31]; return outp; }
pub fn foldOkay(text: []const u8) bool { if (text.len != CF.fold and text.len != CF.fold_old) return false; for (text) |chrz| { if (LUTZ[chrz] == 255) return false; } return true; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
