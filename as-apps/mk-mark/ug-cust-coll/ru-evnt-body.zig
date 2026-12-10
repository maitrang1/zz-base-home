// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event ids and JSON bodies: ask send, use ok, use stop
// Flo: one fixed body shape for all kinds; the id is unique per fact
// I/O: Req (caller) > id and JSON text
// Run: zig build test -Dfile=ru-evnt-body.zig
// ===================================================================
const std = @import("std"); const type3 = @import("st-ugcc-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, rcod: []const u8, cont: []const u8, chan: []const u8, akin: []const u8, camp: []const u8, stat: []const u8, scop: []const u8, proof: []const u8, path: []const u8, hash: []const u8, expr: i64, timz: i64 };
pub const ASK = "ugcc.ask.send"; pub const USEOK = "ugcc.use.ok"; pub const STOPZ = "ugcc.use.stop";
pub fn evntMake(allo: std.mem.Allocator, kind: []const u8, req: type3.Req, timz: i64) !Evnt { const idkz = try std.fmt.allocPrint(allo, "{s}:{s}", .{ kind, req.rcod }); const body: Body = .{ .idkz = idkz, .kind = kind, .rcod = req.rcod, .cont = req.cont, .chan = req.chan, .akin = req.akin, .camp = req.camp, .stat = req.stat, .scop = req.scop, .proof = req.proof, .path = req.path, .hash = req.hash, .expr = req.expr, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
