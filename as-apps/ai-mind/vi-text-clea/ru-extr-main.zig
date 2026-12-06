// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pull car and truck fields (price, km, year, gearbox, load) out of one cleaned message
// Flo: fold text (no case, no accents) > price > km or miles > year, gear, tấn, khối > one Fields record with warn bits
// I/O: cleaned message text (caller) > Fields (numbers in VND, km or miles, kg, litres); rejects unclear input, never guesses
// ===================================================================
const std = @import("std"); const gate = @import("ru-sync-gate.zig"); const nb = @import("ru-extr-numb.zig"); const pric = @import("ru-extr-pric.zig"); const kmil = @import("ru-extr-kmil.zig"); const misc = @import("ru-extr-misc.zig");
pub const WARN_BUF = 128;
pub const Fields = struct { pric_publ: ?u64 = null, pric_priv: ?u64 = null, km: ?u64 = null, mile: bool = false, year: ?u16 = null, gear: []const u8 = "", ton_kg: ?u64 = null, vol_l: ?u64 = null, warn: u16 = 0 };
pub fn extrRun(allo: std.mem.Allocator, text: []const u8) !Fields { const fold = try gate.foldText(allo, text); const prz = pric.pricRun(fold); const kmz = kmil.kmRun(fold); const msc = misc.miscRun(fold);
return .{ .pric_publ = prz.publ, .pric_priv = prz.priv, .km = kmz.val, .mile = kmz.mile, .year = msc.year, .gear = msc.gear, .ton_kg = msc.ton_kg, .vol_l = msc.vol_l, .warn = prz.warn | kmz.warn | msc.warn }; }
pub fn hasAny(fld: Fields) bool { return fld.pric_publ != null or fld.pric_priv != null or fld.km != null or fld.year != null or fld.gear.len > 0 or fld.ton_kg != null or fld.vol_l != null; }
pub fn warnText(buf: *[WARN_BUF]u8, bits: u16) []const u8 { var len: usize = 0; for (nb.WARN, 0..) |name, idx| { if (bits & (@as(u16, 1) << @intCast(idx)) == 0) continue; if (len > 0) { buf[len] = ','; len += 1; } @memcpy(buf[len .. len + name.len], name); len += name.len; } return buf[0..len]; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
