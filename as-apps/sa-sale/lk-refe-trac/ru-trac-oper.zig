// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Record one mock order row and decide its match against the code mirror: conf, unkn or retd
// Flo: look up the code by text > unknown = unkn > retired past grace = retd > else conf, one event
// I/O: Dbzz + Conf + checked order values (caller) > Tout; the caller owns the transaction
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const sqli = @import("st-trac-sqli.zig"); const csto = @import("st-trac-code.zig"); const osto = @import("st-trac-ordr.zig"); const esto = @import("st-trac-evnt.zig"); const ebod = @import("ru-evnt-body.zig"); const vali = @import("ru-trac-vali.zig");
const DAY: i64 = 86400000;
pub const Tout = struct { keyz: i64, ordz: []const u8, matc: []const u8, same: bool, event: bool };
pub fn trakOne(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, conf: cfgz.Conf, val: vali.Oval, nowz: i64) !Tout { if (try osto.getOrdz(dbzz, allo, val.ordz)) |oldz| return .{ .keyz = oldz.keyz, .ordz = oldz.ordz, .matc = oldz.matc, .same = true, .event = false };
const cod = try csto.getCodz(dbzz, allo, val.codz); const matc: []const u8 = if (cod == null) "unkn" else if (std.mem.eql(u8, cod.?.stat, "ret") and val.timz > cod.?.rett + @as(i64, conf.retr_grac_days) * DAY) "retd" else "conf";
const keyz = try osto.insert(dbzz, allo, .{ .ordz = val.ordz, .codz = val.codz, .cust = val.cust, .amnt = val.amnt, .timz = val.timz, .matc = matc }); var evnt = false;
if (std.mem.eql(u8, matc, "conf")) { const ord: @import("st-trac-type.zig").Ordr = .{ .keyz = keyz, .ordz = val.ordz, .codz = val.codz, .cust = val.cust, .amnt = val.amnt, .timz = val.timz, .matc = matc }; const evz = try ebod.evntMake(allo, ord, cod.?, nowz); evnt = try esto.add(dbzz, evz.idkz, ebod.CONF, evz.body, nowz); }
return .{ .keyz = keyz, .ordz = val.ordz, .matc = matc, .same = false, .event = evnt }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
