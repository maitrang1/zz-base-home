// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the asking price (chào) and the buy-in price (thu) from folded chat text
// Flo: find chao / thu / gia > skip filler words > number + unit (tr, ty, cu, chai, toi, lit, bare, 1t010) > range check > one value or a clash
// I/O: folded lower-case ASCII text (caller) > Pric in VND (publ = chao or gia, priv = thu) + warn bits; pure
// ===================================================================
const std = @import("std"); const nb = @import("ru-extr-numb.zig");
const CF = .{ .tr = 1000000, .ty = 1000000000, .lit = 100000, .minz = 5000000, .dmin = 1000000, .maxz = 100000000000, .bmin = 30, .bmax = 9999, .tail = 3, .fill = @as([]const []const u8, &.{ "ban", "gia", "anh", "em", "xuong", "con", "ha", "giam", "bot" }), .drop = @as([]const []const u8, &.{ "xuong", "giam", "bot" }), .nope = @as([]const []const u8, &.{ "gia", "chut", "van", "v", "km" }),.tru = @as([]const []const u8, &.{ "tr", "trieu", "cu", "chai" }), .tyu = @as([]const []const u8, &.{ "ty", "toi" }), .litu = @as([]const []const u8, &.{"lit"}) };
pub const Pric = struct { publ: ?u64 = null, priv: ?u64 = null, warn: u16 = 0 };
fn tailTr(txt: []const u8, from: usize) u64 { var pos = from; if (pos < txt.len and txt[pos] == ' ') pos += 1; if (pos >= txt.len or !nb.isDig(txt[pos])) return 0; var end = pos; while (end < txt.len and nb.isDig(txt[end])) end += 1; const lenz = end - pos; if (lenz > CF.tail) return 0; if (end < txt.len and nb.isSep(txt[end]) and end + 1 < txt.len and nb.isDig(txt[end + 1])) return 0;
if (nb.wordAt(txt, end)) |wrd| { if (!nb.inSet(wrd.word, CF.tru)) return 0; } const valu = nb.digVal(txt[pos..end]); return (switch (lenz) { 1 => valu * 100, 2 => valu * 10, else => valu }) * CF.tr; }
fn tyTail(txt: []const u8, from: usize) ?u64 { var end = from; while (end < txt.len and nb.isDig(txt[end])) end += 1; if (end - from != CF.tail) return null; if (end + 1 < txt.len and nb.isSep(txt[end]) and nb.isDig(txt[end + 1])) return null;
if (nb.wordAt(txt, end)) |wrd| { if (!nb.inSet(wrd.word, CF.tru)) return null; } return nb.digVal(txt[from..end]) * CF.tr; }
pub fn tyShort(txt: []const u8) bool { for (txt, 0..) |chr, idx| { if (chr != 't' or idx == 0 or tyTail(txt, idx + 1) == null) continue; if (nb.isDig(txt[idx - 1]) or (txt[idx - 1] == ' ' and idx > 1 and nb.isDig(txt[idx - 2]))) return true; } return false; }
fn moneyAt(txt: []const u8, from: usize, fillz: bool) error{Range}!?u64 { var pos = nb.skipSeps(txt, from);
var dropz = false; if (fillz) { var left: u32 = 2; while (left > 0) : (left -= 1) { const wrd = nb.wordAt(txt, pos) orelse break; if (!nb.inSet(wrd.word, CF.fill)) break; if (nb.inSet(wrd.word, CF.drop)) dropz = true; pos = nb.skipSeps(txt, wrd.end); } }
const num = nb.numAt(txt, pos) orelse return null; var valu: u64 = 0;
if (nb.unitAt(txt, num.end)) |uni| { if (nb.inSet(uni.word, CF.tyu)) { valu = (nb.scale(num, CF.ty) orelse return error.Range) + tailTr(txt, uni.end); } else if (nb.inSet(uni.word, CF.tru)) { valu = nb.amount(num, CF.tr) orelse return error.Range; } else if (nb.inSet(uni.word, CF.litu)) { valu = nb.amount(num, CF.lit) orelse return error.Range; } else if (std.mem.eql(u8, uni.word, "t") and num.grp == 0 and num.whole > 0 and num.whole < 100) { const tail = tyTail(txt, uni.end) orelse return bare(num); valu = (nb.scale(num, CF.ty) orelse return error.Range) + tail; } else { return bareDrop(txt, num, dropz); } } else return bareDrop(txt, num, dropz);
const lowz: u64 = if (dropz) CF.dmin else CF.minz; if (valu < lowz or valu > CF.maxz) return error.Range; return valu; }
// after xuong / giam / bot a small bare number is money off, in millions; the product app subtracts it
fn bareDrop(txt: []const u8, num: nb.Num, dropz: bool) error{Range}!?u64 { if (dropz and num.frac.len == 0 and !num.sep3) { if (num.thou) |intv| { if (intv > 0 and intv < CF.bmin) return if (notMoney(txt, num.end)) null else intv * CF.tr; } } return bare(num); }
// "giảm 5%", "xuống 1 giá", "bớt 2 chút", "giảm 5 vạn" count no money
fn notMoney(txt: []const u8, from: usize) bool { var pos = from; while (pos < txt.len and txt[pos] == ' ') pos += 1; if (pos >= txt.len) return false; if (txt[pos] == '%') return true; const wrd = nb.wordAt(txt, pos) orelse return false; return nb.inSet(wrd.word, CF.nope); }
fn bare(num: nb.Num) error{Range}!?u64 { if (num.frac.len > 0 and !num.sep3) return null; const intv = num.thou orelse return null; if (intv >= CF.bmin and intv <= CF.bmax) return intv * CF.tr; if (intv >= CF.minz and intv <= CF.maxz) return intv; return null; }
pub fn pricRun(txt: []const u8) Pric { var outp: Pric = .{}; var chao: nb.One = .{}; var thuu: nb.One = .{}; var giaa: nb.One = .{}; var pos: usize = 0;
while (pos < txt.len) { if (!nb.isLett(txt[pos])) { pos += 1; continue; } const wrd = nb.wordAt(txt, pos).?; pos = wrd.end; var slot: *nb.One = undefined; var fillz = true;
if (std.mem.eql(u8, wrd.word, "chao")) { slot = &chao; } else if (std.mem.eql(u8, wrd.word, "thu")) { slot = &thuu; } else if (std.mem.eql(u8, wrd.word, "gia")) { slot = &giaa; fillz = false; } else continue;
if (moneyAt(txt, wrd.end, fillz)) |got| { if (got) |valu| slot.put(valu); } else |_| outp.warn |= nb.warnBit("price_range"); }
outp.publ = if (chao.has) chao.get() else giaa.get(); outp.priv = thuu.get(); if (chao.multi or (!chao.has and giaa.multi) or thuu.multi) outp.warn |= nb.warnBit("price_multi"); return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
