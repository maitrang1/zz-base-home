// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for code issued and code retired (no personal data)
// Flo: kind + code row > id kind:code + one JSON object
// I/O: Code + kind + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-refe-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, codz: []const u8, plat: []const u8, hand: []const u8, camp: []const u8, rfer: i64, refe: i64, stat: []const u8, timz: i64 };
pub const ISSU = "refe.code.issu"; pub const RETR = "refe.code.retr";
pub fn evntMake(allo: std.mem.Allocator, kind: []const u8, cod: type3.Code, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{s}", .{ kind, cod.codz }); const body: Body = .{ .idkz = idkz, .kind = kind, .codz = cod.codz, .plat = cod.plat, .hand = cod.hand, .camp = cod.camp, .rfer = cod.rfer, .refe = cod.refe, .stat = cod.stat, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
