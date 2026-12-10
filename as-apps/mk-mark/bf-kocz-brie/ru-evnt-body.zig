// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for a saved or moved brief (no note, no post text)
// Flo: brief row + counter > unique id + one JSON object
// I/O: Brie + nth + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-brie-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
pub const UPDA = "kocz.brie.upda";
const Bbod = struct { idkz: []const u8, kind: []const u8, plat: []const u8, hand: []const u8, camp: []const u8, bkin: []const u8, star: i64, endd: i64, fee: i64, dlvr: i64, stat: []const u8, timz: i64 };
pub fn prefMake(allo: std.mem.Allocator, bri: type3.Brie) ![]const u8 { return std.fmt.allocPrint(allo, "{s}:{d}:", .{ UPDA, bri.keyz }); }
pub fn evntMake(allo: std.mem.Allocator, bri: type3.Brie, nthz: i64, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}{d}", .{ try prefMake(allo, bri), nthz }); const body: Bbod = .{ .idkz = idkz, .kind = UPDA, .plat = bri.plat, .hand = bri.hand, .camp = bri.camp, .bkin = bri.kind, .star = bri.star, .endd = bri.endd, .fee = bri.fee, .dlvr = bri.dlvr, .stat = bri.stat, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
