// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Decide which empty fields of a message are worth an AI look
// Flo: take the fields the rules found + the text > a field is wanted only if it is empty AND the text hints at it (or the rules warned) > bit mask
// I/O: Stored flags + folded collapsed text (caller) > u16 mask of chek.Fld bits; 0 = no AI call; pure
// ===================================================================
const std = @import("std"); const nb = @import("ru-extr-numb.zig"); const ck = @import("ru-revi-chek.zig");
const CF = .{ .pun = @as([]const []const u8, &.{ "tr", "trieu", "cu", "chai", "ty", "toi", "lit" }), .pkw = @as([]const []const u8, &.{ "chao", "thu", "gia" }), .kun = @as([]const []const u8, &.{ "km", "v", "van", "mile", "miles", "ngan", "nghin" }), .kkw = @as([]const []const u8, &.{ "odo", "chay", "mile", "miles", "van", "km" }), .gph = @as([]const []const u8, &.{ "auto", "tu dong", "so tay", "hop so" }) };
pub const Stored = struct { publ: bool = false, priv: bool = false, km: bool = false, year: bool = false, gear: bool = false, ton: bool = false, vol: bool = false, warn: u16 = 0 };
fn warnHas(warn: u16, name: []const u8) bool { return warn & nb.warnBit(name) != 0; }
fn anyWord(hay: []const u8, set: []const []const u8) bool { for (set) |wrd| { if (ck.hasWord(hay, wrd)) return true; } return false; }
fn numUnit(hay: []const u8, set: []const []const u8) bool { var idx: usize = 0; while (idx < hay.len) : (idx += 1) { if (!nb.numStart(hay, idx)) continue; const nm = nb.numAt(hay, idx) orelse continue; if (nb.unitAt(hay, nm.end)) |wrd| { if (nb.inSet(wrd.word, set)) return true; } } return false; }
fn hasDig(hay: []const u8) bool { for (hay) |byt| { if (nb.isDig(byt)) return true; } return false; }
pub fn warnOf(txt: []const u8) u16 { var bits: u16 = 0; var itr = std.mem.splitScalar(u8, txt, ','); while (itr.next()) |nam| { for (nb.WARN) |wrn| { if (std.mem.eql(u8, wrn, nam)) bits |= nb.warnBit(nam); } } return bits; }
pub fn wantOf(st: Stored, hay: []const u8) u16 { var mask: u16 = 0; const dig = hasDig(hay);
if (!st.publ and !st.priv and ((dig and (numUnit(hay, CF.pun) or anyWord(hay, CF.pkw))) or warnHas(st.warn, "price_multi") or warnHas(st.warn, "price_range"))) mask |= ck.bitOf(.pric_publ) | ck.bitOf(.pric_priv);
if (!st.km and ((dig and (numUnit(hay, CF.kun) or anyWord(hay, CF.kkw))) or warnHas(st.warn, "km_multi") or warnHas(st.warn, "km_range"))) mask |= ck.bitOf(.km);
if (!st.year and ((dig and ck.yearScan(hay).cnt > 0) or warnHas(st.warn, "year_multi"))) mask |= ck.bitOf(.year);
if (!st.gear and (anyWord(hay, CF.gph) or warnHas(st.warn, "gear_multi"))) mask |= ck.bitOf(.gear);
if (!st.ton and ((dig and ck.hasWord(hay, "tan")) or warnHas(st.warn, "ton_multi") or warnHas(st.warn, "ton_range"))) mask |= ck.bitOf(.ton_kg);
if (!st.vol and ((dig and ck.hasWord(hay, "khoi")) or warnHas(st.warn, "vol_multi") or warnHas(st.warn, "vol_range"))) mask |= ck.bitOf(.vol_l);
return mask; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
