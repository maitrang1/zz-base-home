// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Number and word helpers for the field extractor (folded ASCII text)
// Flo: numAt reads 1.145 / 1,5 / 12.000 as ambiguous groups > amount scales by a unit > One keeps one value or marks a clash
// I/O: folded lower-case text slice + position (caller) > Num, u64 amount, word span; pure, no allocation
// ===================================================================
const std = @import("std");
const CF = .{ .maxd = 15, .head = 12, .limz = 1000000000000000 };
pub const WARN = [_][]const u8{ "price_multi", "price_range", "km_multi", "km_range", "year_multi", "gear_multi", "ton_multi", "ton_range", "vol_multi", "vol_range" };
pub const Num = struct { whole: u64, frac: []const u8, thou: ?u64, sep3: bool, grp: u32, end: usize };
pub const Word = struct { word: []const u8, end: usize };
pub const One = struct { val: u64 = 0, has: bool = false, multi: bool = false,
pub fn put(self: *One, valu: u64) void { if (!self.has) { self.val = valu; self.has = true; } else if (self.val != valu) self.multi = true; }
pub fn get(self: One) ?u64 { return if (self.has and !self.multi) self.val else null; } };
pub fn warnBit(name: []const u8) u16 { for (WARN, 0..) |item, idx| { if (std.mem.eql(u8, item, name)) return @as(u16, 1) << @intCast(idx); } unreachable; }
pub fn isDig(byt: u8) bool { return byt >= '0' and byt <= '9'; }
pub fn isLett(byt: u8) bool { return std.ascii.isAlphabetic(byt); }
pub fn isSep(byt: u8) bool { return byt == '.' or byt == ','; }
fn dval(digs: []const u8) u64 { var outp: u64 = 0; for (digs) |chr| outp = outp * 10 + (chr - '0'); return outp; }
fn pow10(cnt: usize) u64 { var outp: u64 = 1; for (0..cnt) |_| outp *= 10; return outp; }
pub fn digVal(digs: []const u8) u64 { return dval(digs); }
pub fn numAt(txt: []const u8, at: usize) ?Num { if (at >= txt.len or !isDig(txt[at])) return null; var idx = at; while (idx < txt.len and isDig(txt[idx])) idx += 1; const head = txt[at..idx]; if (head.len > CF.head) return null;
var thou: u64 = dval(head); var all3 = true; var ngrp: u32 = 0; var frac: []const u8 = ""; var tot = head.len;
while (idx + 1 < txt.len and isSep(txt[idx]) and isDig(txt[idx + 1])) { var kkk = idx + 1; while (kkk < txt.len and isDig(txt[kkk])) kkk += 1; const grp = txt[idx + 1 .. kkk]; ngrp += 1; frac = grp; if (grp.len != 3) all3 = false; tot += grp.len; if (tot > CF.maxd) return null; thou = thou * pow10(grp.len) + dval(grp); idx = kkk; }
if (ngrp >= 2 and !all3) return null; const one3 = ngrp == 1 and frac.len == 3; return .{ .whole = dval(head), .frac = if (ngrp == 1) frac else "", .thou = if (ngrp == 0 or all3) thou else null, .sep3 = one3, .grp = ngrp, .end = idx }; }
pub fn scale(nm: Num, unit: u64) ?u64 { if (nm.grp > 1 or nm.frac.len > 9) return null; var valu: u128 = @as(u128, nm.whole) * unit; if (nm.frac.len > 0) valu += @as(u128, dval(nm.frac)) * unit / pow10(nm.frac.len); if (valu > CF.limz) return null; return @intCast(valu); }
pub fn amount(nm: Num, unit: u64) ?u64 { if (nm.sep3 or nm.frac.len == 0) { const intv = nm.thou orelse return null; const valu = @as(u128, intv) * unit; if (valu > CF.limz) return null; return @intCast(valu); } return scale(nm, unit); }
pub fn wordEnd(txt: []const u8, at: usize) usize { var idx = at; while (idx < txt.len and isLett(txt[idx])) idx += 1; return idx; }
pub fn wordAt(txt: []const u8, at: usize) ?Word { if (at >= txt.len or !isLett(txt[at])) return null; const end = wordEnd(txt, at); return .{ .word = txt[at..end], .end = end }; }
pub fn unitAt(txt: []const u8, pos: usize) ?Word { var idx = pos; if (idx < txt.len and txt[idx] == ' ') idx += 1; return wordAt(txt, idx); }
pub fn skipSeps(txt: []const u8, pos: usize) usize { var idx = pos; while (idx < txt.len and (txt[idx] == ' ' or txt[idx] == '\n' or txt[idx] == '\r' or txt[idx] == '\t' or txt[idx] == ':' or txt[idx] == '-' or txt[idx] == '=' or txt[idx] == '>' or txt[idx] == '~' or txt[idx] == ',')) idx += 1; return idx; }
pub fn inSet(word: []const u8, set: []const []const u8) bool { for (set) |item| { if (std.mem.eql(u8, item, word)) return true; } return false; }
pub fn numStart(txt: []const u8, idx: usize) bool { if (!isDig(txt[idx])) return false; if (idx == 0) return true; if (isDig(txt[idx - 1])) return false; return !(isSep(txt[idx - 1]) and idx > 1 and isDig(txt[idx - 2])); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
