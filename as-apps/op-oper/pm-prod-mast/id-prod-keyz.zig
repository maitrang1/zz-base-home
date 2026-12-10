// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Product codes: private pr_ + 32 random base32 + 1 GF(32) check char (the pn-part-dire pa_ rule); public <niche>_XXXX_XXXX, 7 random + 1 check from 31 symbols with no 0 O 1 I L (weighted sum mod 31 = 0); forgiving lookup
// Flo: privMake: 160 random bits > 32 chars > check | publMake: 7 draws (reject 31) > check > niche_ABCD_EFGH | publNorm: drop case _ - space > niche + 8 > symbols + check > canonical or null
// I/O: Io random (caller) > code; text > bool or canonical code
// ===================================================================
const std = @import("std");
pub const CF = .{ .pref = "pr_", .alph = "0123456789abcdefghjkmnpqrstvwxyz", .body = 32, .tota = 36, .poly = 0x25, .bits = 5, .pubs = "23456789ABCDEFGHJKMNPQRSTUVWXYZ", .publ = 8, .pubt = 14 };
pub const Priv = [CF.tota]u8;
pub const Publ = [CF.pubt]u8;
fn mulA(valu: u8) u8 { const shif: u8 = valu << 1; return if (shif & 32 != 0) (shif ^ CF.poly) & 31 else shif; }
const WEIZ: [CF.body]u8 = blk: { var arrz: [CF.body]u8 = undefined; var curr: u8 = 1; for (&arrz) |*slot| { slot.* = curr; curr = mulA(curr); } break :blk arrz; };
const LUTZ: [256]u8 = blk: { var arrz: [256]u8 = @splat(255); for (CF.alph, 0..) |chrz, indx| arrz[chrz] = @intCast(indx); break :blk arrz; };
const LUTP: [256]u8 = blk: { var arrz: [256]u8 = @splat(255); for (CF.pubs, 0..) |chrz, indx| arrz[chrz] = @intCast(indx); break :blk arrz; };
fn gfMulz(left: u8, righ: u8) u8 { var resu: u8 = 0; var xxxx = left; var yyyy = righ; while (yyyy != 0) : (yyyy >>= 1) { if (yyyy & 1 != 0) resu ^= xxxx; xxxx = mulA(xxxx); } return resu; }
fn chekCalc(valz: *const [CF.body]u8) u8 { var sumz: u8 = 0; for (valz, 0..) |valu, indx| sumz ^= gfMulz(WEIZ[indx], valu); return gfMulz(sumz, WEIZ[30]); }
pub fn privMake(iozz: std.Io) Priv { var rndz: [21]u8 = @splat(0); iozz.random(rndz[0..20]); var valz: [CF.body]u8 = undefined; var outp: Priv = undefined; @memcpy(outp[0..CF.pref.len], CF.pref); for (0..CF.body) |indx| { const posz = indx * CF.bits; const byte = posz / 8; const offz: u4 = @intCast(posz % 8); const word: u16 = (@as(u16, rndz[byte]) << 8) | rndz[byte + 1]; valz[indx] = @intCast((word >> (16 - 5 - offz)) & 31); outp[CF.pref.len + indx] = CF.alph[valz[indx]]; } outp[CF.tota - 1] = CF.alph[chekCalc(&valz)]; return outp; }
pub fn privOkay(text: []const u8) bool { if (text.len != CF.tota or !std.mem.startsWith(u8, text, CF.pref)) return false; var valz: [CF.body]u8 = undefined; for (0..CF.body) |indx| { const valu = LUTZ[text[CF.pref.len + indx]]; if (valu == 255) return false; valz[indx] = valu; } const chek = LUTZ[text[CF.tota - 1]]; return chek != 255 and chek == chekCalc(&valz); }
// public check: sum of (position + 1) x value over all 8 symbols = 0 mod 31 (31 is prime: any one wrong symbol or one swap of two neighbors breaks it)
fn pubSum(valz: []const u8) u32 { var sumz: u32 = 0; for (valz, 0..) |valu, indx| sumz += @as(u32, @intCast(indx + 1)) * valu; return sumz % 31; }
pub fn publFrom(nich: []const u8, rand: *const [7]u8) Publ { var valz: [CF.publ]u8 = undefined; for (rand, 0..) |valu, indx| valz[indx] = valu % 31; valz[7] = @intCast(((31 - pubSum(valz[0..7])) % 31) * 4 % 31); var outp: Publ = undefined; @memcpy(outp[0..4], nich[0..4]); outp[4] = '_'; outp[9] = '_'; for (valz, 0..) |valu, indx| outp[if (indx < 4) 5 + indx else 6 + indx] = CF.pubs[valu]; return outp; }
pub fn publMake(iozz: std.Io, nich: []const u8) Publ { var rand: [7]u8 = undefined; var have: usize = 0; while (have < 7) { var byte: [16]u8 = undefined; iozz.random(&byte); for (byte) |one| { const valu = one & 31; if (valu == 31 or have == 7) continue; rand[have] = valu; have += 1; } } return publFrom(nich, &rand); }
// forgiving lookup: case, '_', '-' and spaces are ignored; returns the canonical code, or null (bad shape, a symbol not in the set, wrong check)
pub fn publNorm(text: []const u8) ?Publ { var flat: [CF.pubt]u8 = undefined; var lenz: usize = 0; for (text) |chrz| { if (chrz == '_' or chrz == '-' or chrz == ' ') continue; if (lenz == 12) return null; flat[lenz] = chrz; lenz += 1; } if (lenz != 12) return null; var outp: Publ = undefined; var valz: [CF.publ]u8 = undefined; for (0..4) |indx| { const low = std.ascii.toLower(flat[indx]); if (low < 'a' or low > 'z') return null; outp[indx] = low; } outp[4] = '_'; outp[9] = '_';
for (0..CF.publ) |indx| { const upp = std.ascii.toUpper(flat[4 + indx]); const valu = LUTP[upp]; if (valu == 255) return null; valz[indx] = valu; outp[if (indx < 4) 5 + indx else 6 + indx] = upp; } if (pubSum(&valz) != 0) return null; return outp; }
pub fn publOkay(text: []const u8) bool { const norm = publNorm(text) orelse return false; return std.mem.eql(u8, &norm, text); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
