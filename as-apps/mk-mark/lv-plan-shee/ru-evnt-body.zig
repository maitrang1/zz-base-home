// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event ids and JSON bodies: session start, stop, remind and pin show
// Flo: one fixed body shape for all four kinds; the id is unique per fact
// I/O: Sess + Pin (caller) > id and JSON text
// Run: zig build test -Dfile=ru-evnt-body.zig
// ===================================================================
const std = @import("std"); const type3 = @import("st-plan-type.zig");
pub const Evnt = struct { idkz: []const u8, body: []const u8 };
const Body = struct { idkz: []const u8, kind: []const u8, scod: []const u8, host: []const u8, chan: []const u8, titl: []const u8, star: i64, endz: i64, stat: []const u8, lead: i64, ordz: i64, skuz: []const u8, offs: i64, scrp: []const u8, timz: i64 };
pub const START = "lvps.sess.start"; pub const STOP = "lvps.sess.stop"; pub const REMI = "lvps.sess.remind"; pub const PINZ = "lvps.pin.show";
fn make(allo: std.mem.Allocator, idkz: []const u8, kind: []const u8, ses: type3.Sess, lead: i64, pin: type3.Pin, timz: i64) !Evnt { const body: Body = .{ .idkz = idkz, .kind = kind, .scod = ses.scod, .host = ses.host, .chan = ses.chan, .titl = ses.titl, .star = ses.star, .endz = ses.endz, .stat = ses.stat, .lead = lead, .ordz = pin.ordz, .skuz = pin.skuz, .offs = pin.offs, .scrp = pin.scrp, .timz = timz }; return .{ .idkz = idkz, .body = try std.json.Stringify.valueAlloc(allo, body, .{}) }; }
pub fn evntMake(allo: std.mem.Allocator, kind: []const u8, ses: type3.Sess, timz: i64) !Evnt { return make(allo, try std.fmt.allocPrint(allo, "{s}:{s}", .{ kind, ses.scod }), kind, ses, 0, .{}, timz); }
pub fn evntRemi(allo: std.mem.Allocator, ses: type3.Sess, lead: i64, timz: i64) !Evnt { return make(allo, try std.fmt.allocPrint(allo, "{s}:{s}:{d}", .{ REMI, ses.scod, lead }), REMI, ses, lead, .{}, timz); }
pub fn evntPin(allo: std.mem.Allocator, ses: type3.Sess, pin: type3.Pin, timz: i64) !Evnt { return make(allo, try std.fmt.allocPrint(allo, "{s}:{s}:{d}", .{ PINZ, ses.scod, pin.ordz }), PINZ, ses, 0, pin, timz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
