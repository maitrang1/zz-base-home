// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check an AI pick: quote must be in the text, our parser reads the value
// Flo: fold + collapse quote and text > quote must sit in the text > the extractor parsers read the quote alone > one clear value or a no
// I/O: field + quote (AI) + folded text (caller) > Val (number, unit, gear) or null; the AI never gives the number; allo is an arena (nothing is freed here)
// ===================================================================
const std = @import("std"); const gate = @import("ru-sync-gate.zig"); const nb = @import("ru-extr-numb.zig"); const pric = @import("ru-extr-pric.zig"); const kmil = @import("ru-extr-kmil.zig"); const misc = @import("ru-extr-misc.zig");
pub const FN = [_][]const u8{ "pric_publ", "pric_priv", "km", "year", "gear", "ton_kg", "vol_l" };
pub const Fld = enum(u3) { pric_publ, pric_priv, km, year, gear, ton_kg, vol_l };
const CF = .{ .qmax = 120, .ymin = 1990, .ymax = 2035, .ylen = 4, .units = @as([]const []const u8, &.{ "tr", "trieu", "ty", "toi", "cu", "chai", "lit", "km", "k", "v", "van", "tan", "khoi", "l", "m", "kg", "ngan", "nghin", "mile", "miles" }) };
pub const Val = struct { num: u64 = 0, mile: bool = false, gear: []const u8 = "" };
pub fn fldOf(name: []const u8) ?Fld { for (FN, 0..) |item, idx| { if (std.mem.eql(u8, item, name)) return @enumFromInt(idx); } return null; }
pub fn bitOf(fld: Fld) u16 { return @as(u16, 1) << @intFromEnum(fld); }
pub fn collapse(allo: std.mem.Allocator, txt: []const u8) ![]u8 { var out: std.ArrayList(u8) = .empty; errdefer out.deinit(allo); var gap = false; for (txt) |byt| { if (byt == ' ' or byt == '\n' or byt == '\r' or byt == '\t') { gap = out.items.len > 0; continue; } if (gap) { try out.append(allo, ' '); gap = false; } try out.append(allo, byt); } return out.toOwnedSlice(allo); }
pub fn hayOf(allo: std.mem.Allocator, text: []const u8) ![]u8 { return collapse(allo, try gate.foldText(allo, text)); }
fn withKey(buf: []u8, key: []const u8, quo: []const u8) []const u8 { @memcpy(buf[0..key.len], key); @memcpy(buf[key.len .. key.len + quo.len], quo); return buf[0 .. key.len + quo.len]; }
fn priceRole(res: pric.Pric, publ: bool) struct { mine: ?u64, oth: ?u64 } { return .{ .mine = if (publ) res.publ else res.priv, .oth = if (publ) res.priv else res.publ }; }
fn priceOf(quo: []const u8, publ: bool) ?u64 { const dir = pric.pricRun(quo); if (dir.warn != 0) return null; const rol = priceRole(dir, publ); if (rol.oth != null) return null; if (rol.mine) |val| return val;
if (pric.tyShort(quo)) return null; var buf: [CF.qmax + 8]u8 = undefined; const res = pric.pricRun(withKey(&buf, if (publ) "chao " else "thu ", quo)); if (res.warn != 0) return null; const rl2 = priceRole(res, publ); if (rl2.oth != null) return null; return rl2.mine; }
fn kmOf(quo: []const u8) ?Val { const dir = kmil.kmRun(quo); if (dir.warn != 0) return null; if (dir.val) |val| return .{ .num = val, .mile = dir.mile }; if (quo.len == 0 or !nb.isDig(quo[0])) return null; var buf: [CF.qmax + 8]u8 = undefined; const odo = kmil.kmRun(withKey(&buf, "odo ", quo)); if (odo.warn != 0) return null; if (odo.val) |val| return .{ .num = val, .mile = odo.mile }; return null; }
pub const Years = struct { cnt: u32 = 0, val: u64 = 0 };
pub fn yearScan(quo: []const u8) Years { var out: Years = .{}; var idx: usize = 0; while (idx < quo.len) { if (!nb.numStart(quo, idx)) { idx += 1; continue; } var end = idx; while (end < quo.len and nb.isDig(quo[end])) end += 1; const beg = idx; idx = end; if (end - beg != CF.ylen) continue; if (beg > 1 and (quo[beg - 1] == '/' or quo[beg - 1] == '-') and nb.isDig(quo[beg - 2])) continue; if (end + 1 < quo.len and nb.isSep(quo[end]) and nb.isDig(quo[end + 1])) continue; const val = nb.digVal(quo[beg..end]); if (val < CF.ymin or val > CF.ymax) continue; if (nb.unitAt(quo, end)) |wrd| { if (nb.inSet(wrd.word, CF.units)) continue; } if (out.cnt == 0 or out.val != val) out.cnt += 1; out.val = val; } return out; }
fn bareYear(quo: []const u8) ?u64 { const yrs = yearScan(quo); return if (yrs.cnt == 1) yrs.val else null; }
fn yearOf(quo: []const u8) ?u64 { const msc = misc.miscRun(quo); if (msc.warn != 0) return null; if (msc.year) |yyy| return yyy; return bareYear(quo); }
pub fn hasWord(txt: []const u8, wrd: []const u8) bool { var from: usize = 0; while (std.mem.indexOfPos(u8, txt, from, wrd)) |at| { const end = at + wrd.len; const left = at == 0 or !nb.isLett(txt[at - 1]); const rite = end >= txt.len or !nb.isLett(txt[end]); if (left and rite) return true; from = at + 1; } return false; }
fn gearOf(quo: []const u8) ?[]const u8 { const msc = misc.miscRun(quo); if (msc.warn != 0) return null; if (msc.gear.len > 0) return msc.gear; const aut = hasWord(quo, "auto") or hasWord(quo, "tu dong"); const man = hasWord(quo, "so tay"); if (aut == man) return null; return if (aut) "AT" else "MT"; }
fn loadOf(quo: []const u8, ton: bool) ?u64 { const msc = misc.miscRun(quo); if (msc.warn != 0) return null; return if (ton) msc.ton_kg else msc.vol_l; }
pub fn chekPick(allo: std.mem.Allocator, fld: Fld, quote: []const u8, hay: []const u8) !?Val { const quo = try collapse(allo, try gate.foldText(allo, quote)); if (quo.len == 0 or quo.len > CF.qmax) return null; if (std.mem.indexOf(u8, hay, quo) == null) return null;
return switch (fld) { .pric_publ => if (priceOf(quo, true)) |val| Val{ .num = val } else null, .pric_priv => if (priceOf(quo, false)) |val| Val{ .num = val } else null, .km => kmOf(quo), .year => if (yearOf(quo)) |val| Val{ .num = val } else null, .gear => if (gearOf(quo)) |nam| Val{ .gear = nam } else null, .ton_kg => if (loadOf(quo, true)) |val| Val{ .num = val } else null, .vol_l => if (loadOf(quo, false)) |val| Val{ .num = val } else null }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
