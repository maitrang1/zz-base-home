// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for status changed and deal saved (no note, no name, no link)
// Flo: kind + row > unique id + one JSON object
// I/O: Kocz + Hist or Deal + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-mast-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
pub const STAT = "kocz.mast.stat"; pub const DEAL = "kocz.mast.deal";
const Sbod = struct { idkz: []const u8, kind: []const u8, keyz: i64, plat: []const u8, hand: []const u8, frmz: []const u8, toz: []const u8, whyz: []const u8, timz: i64 };
const Dbod = struct { idkz: []const u8, kind: []const u8, keyz: i64, plat: []const u8, hand: []const u8, camp: []const u8, dkin: []const u8, star: i64, endd: i64, fee: i64, dlvr: i64, stat: []const u8, timz: i64 };
pub fn statMake(allo: std.mem.Allocator, koc: type3.Kocz, his: type3.Hist) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{d}:{d}", .{ STAT, koc.keyz, his.seqz }); const body: Sbod = .{ .idkz = idkz, .kind = STAT, .keyz = koc.keyz, .plat = koc.plat, .hand = koc.hand, .frmz = his.frmz, .toz = his.toz, .whyz = his.whyz, .timz = his.timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
pub fn dealPref(allo: std.mem.Allocator, dea: type3.Deal) ![]const u8 { return std.fmt.allocPrint(allo, "{s}:{d}:", .{ DEAL, dea.keyz }); }
pub fn dealMake(allo: std.mem.Allocator, koc: type3.Kocz, dea: type3.Deal, nthz: i64, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}{d}", .{ try dealPref(allo, dea), nthz }); const body: Dbod = .{ .idkz = idkz, .kind = DEAL, .keyz = koc.keyz, .plat = koc.plat, .hand = koc.hand, .camp = dea.camp, .dkin = dea.kind, .star = dea.star, .endd = dea.endd, .fee = dea.fee, .dlvr = dea.dlvr, .stat = dea.stat, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
