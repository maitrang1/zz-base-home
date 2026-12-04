// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: chek: read-only verdict for one contact + channel, right before a send
// Flo: contact + channel valid > read ledger (damaged = exit 4) > ru-hour-core.chekOf (hours first, then rolling cap) > prints the verdict, returns exit 0 (allowed) or 3 (refused)
// I/O: Ctxz (caller) > stdout document, exit 0/3; nothing is written
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const core = @import("ru-hour-core.zig");
const Docz = struct { allowed: bool, code: []const u8, cont: []const u8, chan: []const u8, coun: u32, capz: u32, cap_dayz: u32 };
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { const cont = try ctx3.contGet(ctx2); const chan = try ctx3.chanGet(ctx2); const rows = try ctx3.rowsGet(ctx2); const nowz = ctx3.nowzMill(ctx2); const verd = core.chekOf(chan, rows, cont, nowz); const okay = verd.code == .allowed; const codz: []const u8 = switch (verd.code) { .allowed => "allowed", .outside_hours => "outside_hours", .cap_hit => "cap_hit" };
const docz: Docz = .{ .allowed = okay, .code = codz, .cont = cont, .chan = chan.chan_name, .coun = verd.coun, .capz = verd.capz, .cap_dayz = chan.cap_dayz }; const plai = try std.fmt.allocPrint(ctx2.allo, "{s}: {s} on {s} ({d}/{d} in {d} days)", .{ codz, cont, chan.chan_name, verd.coun, verd.capz, chan.cap_dayz }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, docz, plai));
return if (okay) 0 else 3; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
