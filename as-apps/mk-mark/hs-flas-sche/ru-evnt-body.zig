// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event id and JSON body for deal start and deal stop (no note)
// Flo: kind + deal row > id kind:dcod + one JSON object
// I/O: Deal + kind + time (caller) > Evnt{idkz, body} (arena owned)
// ===================================================================
const std = @import("std"); const type3 = @import("st-flas-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, dcod: []const u8, skuz: []const u8, chan: []const u8, bpri: i64, dpri: i64, star: i64, endz: i64, stat: []const u8, timz: i64 };
pub const START = "hsfs.deal.start"; pub const STOP = "hsfs.deal.stop";
pub fn evntMake(allo: std.mem.Allocator, kind: []const u8, dea: type3.Deal, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{s}", .{ kind, dea.dcod }); const body: Body = .{ .idkz = idkz, .kind = kind, .dcod = dea.dcod, .skuz = dea.skuz, .chan = dea.chan, .bpri = dea.bpri, .dpri = dea.dpri, .star = dea.star, .endz = dea.endz, .stat = dea.stat, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
