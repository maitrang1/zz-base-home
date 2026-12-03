// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared types for the Google and outbox adapters
// Flo: one call context in, one typed result out: okay, fail (definite), unsu (no clear answer)
// I/O: Vctx (caller) > Resu (name or body, or code + short message, or halt flag)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const Vctx = struct { allo: std.mem.Allocator, gpaz: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, dirz: []const u8, secr: []const u8 };
pub const Kind = enum { okay, fail, unsu };
pub const Resu = struct { kind: Kind, name: []const u8 = "", body: []const u8 = "", code: []const u8 = "", msgz: []const u8 = "", halt: bool = false };
pub fn okayOf(name: []const u8) Resu { return .{ .kind = .okay, .name = name }; }
pub fn failOf(code: []const u8, msgz: []const u8, halt: bool) Resu { return .{ .kind = .fail, .code = code, .msgz = msgz, .halt = halt }; }
pub fn unsuOf(code: []const u8, msgz: []const u8) Resu { return .{ .kind = .unsu, .code = code, .msgz = msgz }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
