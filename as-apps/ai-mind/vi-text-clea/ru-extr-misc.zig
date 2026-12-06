// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read build year, gearbox, truck load (tấn) and box volume (khối) from folded chat text
// Flo: year after sx / doi / san xuat > gear word AT MT CVT or so san / so tu dong > number + tan > number + khoi > one value or a clash
// I/O: folded lower-case ASCII text (caller) > Misc (year, gear name, kg, litres, warn bits); pure; a clash gives no value
// ===================================================================
const std = @import("std"); const nb = @import("ru-extr-numb.zig");
const CF = .{ .ymin = 1990, .ymax = 2035, .ylen = 4, .kilo = 1000, .tenth = 100, .tonmin = 100, .tonmax = 100000, .volmin = 100, .volmax = 100000, .fill = @as([]const []const u8, &.{ "cuoi", "dau", "nam" }), .names = @as([]const []const u8, &.{ "AT", "MT", "CVT" }) };
pub const Misc = struct { year: ?u16 = null, gear: []const u8 = "", ton_kg: ?u64 = null, vol_l: ?u64 = null, warn: u16 = 0 };
fn nextWord(txt: []const u8, end: usize) ?nb.Word { if (end >= txt.len or txt[end] != ' ') return null; return nb.wordAt(txt, end + 1); }
fn yearKwEnd(txt: []const u8, wrd: nb.Word) ?usize { if (std.mem.eql(u8, wrd.word, "sx") or std.mem.eql(u8, wrd.word, "doi")) return wrd.end; if (std.mem.eql(u8, wrd.word, "san")) { const nxt = nextWord(txt, wrd.end) orelse return null; if (std.mem.eql(u8, nxt.word, "xuat")) return nxt.end; } return null; }
fn yearAfter(txt: []const u8, from: usize) ?u64 { var pos = nb.skipSeps(txt, from); if (nb.wordAt(txt, pos)) |wrd| { if (!nb.inSet(wrd.word, CF.fill)) return null; pos = nb.skipSeps(txt, wrd.end); } if (pos >= txt.len or !nb.isDig(txt[pos])) return null; var end = pos; while (end < txt.len and nb.isDig(txt[end])) end += 1; if (end - pos != CF.ylen) return null; const valu = nb.digVal(txt[pos..end]); if (valu < CF.ymin or valu > CF.ymax) return null; return valu; }
fn gearBit(txt: []const u8, wrd: nb.Word) u8 { if (std.mem.eql(u8, wrd.word, "at")) return 1; if (std.mem.eql(u8, wrd.word, "mt")) return 2; if (std.mem.eql(u8, wrd.word, "cvt")) return 4; if (!std.mem.eql(u8, wrd.word, "so")) return 0; const nxt = nextWord(txt, wrd.end) orelse return 0; if (std.mem.eql(u8, nxt.word, "san")) return 2; if (!std.mem.eql(u8, nxt.word, "tu")) return 0; const dng = nextWord(txt, nxt.end) orelse return 0; if (std.mem.eql(u8, dng.word, "dong")) return 1; return 0; }
fn tenthAfter(txt: []const u8, end: usize) u64 { if (end + 1 >= txt.len or txt[end] != ' ' or !nb.isDig(txt[end + 1])) return 0; if (end + 2 < txt.len and (nb.isDig(txt[end + 2]) or nb.isLett(txt[end + 2]))) return 0; return @as(u64, txt[end + 1] - '0') * CF.tenth; }
pub fn miscRun(txt: []const u8) Misc { var outp: Misc = .{}; var year: nb.One = .{}; var ton: nb.One = .{}; var vol: nb.One = .{}; var gears: u8 = 0; var pos: usize = 0;
while (pos < txt.len) { if (nb.numStart(txt, pos)) { const num = nb.numAt(txt, pos) orelse { pos += 1; continue; }; pos = num.end; const unw = nb.unitAt(txt, num.end) orelse continue;
if (std.mem.eql(u8, unw.word, "tan")) { if (nb.scale(num, CF.kilo)) |kgs| { const valu = kgs + (if (num.frac.len == 0 and num.grp == 0) tenthAfter(txt, unw.end) else 0); if (valu < CF.tonmin or valu > CF.tonmax) { outp.warn |= nb.warnBit("ton_range"); } else ton.put(valu); } else outp.warn |= nb.warnBit("ton_range"); }
else if (std.mem.eql(u8, unw.word, "khoi")) { if (nb.scale(num, CF.kilo)) |lit| { if (lit < CF.volmin or lit > CF.volmax) { outp.warn |= nb.warnBit("vol_range"); } else vol.put(lit); } else outp.warn |= nb.warnBit("vol_range"); } continue; }
if (!nb.isLett(txt[pos])) { pos += 1; continue; } const wrd = nb.wordAt(txt, pos).?; pos = wrd.end; gears |= gearBit(txt, wrd); if (yearKwEnd(txt, wrd)) |kend| { if (yearAfter(txt, kend)) |valu| year.put(valu); } }
if (year.multi) outp.warn |= nb.warnBit("year_multi"); if (ton.multi) outp.warn |= nb.warnBit("ton_multi"); if (vol.multi) outp.warn |= nb.warnBit("vol_multi"); if (@popCount(gears) > 1) outp.warn |= nb.warnBit("gear_multi");
if (year.get()) |valu| outp.year = @as(u16, @intCast(valu)); outp.ton_kg = ton.get(); outp.vol_l = vol.get(); if (@popCount(gears) == 1) outp.gear = CF.names[@ctz(gears)]; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
