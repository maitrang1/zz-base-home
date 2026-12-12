// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: What each niche extracts: cars = full car fields + AI audit, every other niche = price only
// Flo: niche id > kind (by name, no default) > field set + extractor version for the settings fingerprint
// I/O: Conf + niche id (caller) > Pick (lists, kind); cleaned text > Fields; pure, no disk access
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const nch = @import("cf-nich-load.zig"); const ex = @import("ru-extr-main.zig"); const nb = @import("ru-extr-numb.zig");
pub const Kind = enum { cars, pric };
pub const Pick = struct { idz: []const u8, cfg: nch.Nich, kind: Kind };
pub const EXTV_CARS: u32 = 1;
pub const EXTV_PRIC: u32 = 2;
// the version of the reader rules: bump it with any ru-extr-* change, and the next live sync reads the stored texts again
pub const RULV = "4";
pub fn kindOf(idz: []const u8) Kind { return if (std.mem.eql(u8, idz, "cars")) .cars else .pric; }
pub fn extvOf(kind: Kind) u32 { return switch (kind) { .cars => EXTV_CARS, .pric => EXTV_PRIC }; }
pub fn pickOf(conf: cfgz.Conf, idz: []const u8) !Pick { const cfg = try nch.nichFind(conf.nich_list, idz); return .{ .idz = idz, .cfg = cfg, .kind = kindOf(idz) }; }
pub fn pricOnly(fld: ex.Fields) ex.Fields { const mask = nb.warnBit("price_multi") | nb.warnBit("price_range"); return .{ .pric_publ = fld.pric_publ, .pric_priv = fld.pric_priv, .warn = fld.warn & mask }; }
pub fn fieldsOf(allo: std.mem.Allocator, kind: Kind, text: []const u8) !ex.Fields { const fld = try ex.extrRun(allo, text); return switch (kind) { .cars => fld, .pric => pricOnly(fld) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
