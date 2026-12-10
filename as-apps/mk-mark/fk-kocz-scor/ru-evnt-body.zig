// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for a saved fake-score row (no note)
// Flo: fake row + counter > unique id + one JSON object
// I/O: Fake + nth + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-scor-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
pub const UPDA = "kocz.fake.scor";
const Mbod = struct { idkz: []const u8, kind: []const u8, plat: []const u8, hand: []const u8, scor: i64, verd: []const u8, know: i64, reas: []const u8, timz: i64 };
pub fn prefMake(allo: std.mem.Allocator, fak: type3.Fake) ![]const u8 { return std.fmt.allocPrint(allo, "{s}:{d}:", .{ UPDA, fak.keyz }); }
pub fn evntMake(allo: std.mem.Allocator, fak: type3.Fake, nthz: i64, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}{d}", .{ try prefMake(allo, fak), nthz }); const body: Mbod = .{ .idkz = idkz, .kind = UPDA, .plat = fak.plat, .hand = fak.hand, .scor = fak.scor, .verd = fak.verd, .know = fak.know, .reas = fak.reas, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
