// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The rename itself: never overwrites, case-only uses temp name
// Flo: pick plain or two-step > rename without replace > put back on a half failure
// I/O: normalized old/new + id > item renamed on disk, or an error
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const osys = @import("ut-osys-adap.zig");
pub const Erro = error{TempExists};
pub fn caseOnly(osy: osys.Osys, old: []const u8, new: []const u8) bool { return osy.caze and osys.eqlz(osy, old, new) and !std.mem.eql(u8, old, new); }
pub fn renaDo(ctxz: *const cx.Ctxz, old: []const u8, new: []const u8, tag: []const u8) !void {
const nold = try ctxz.nati(old);
const nnew = try ctxz.nati(new);
const cwdz = std.Io.Dir.cwd();
if (!caseOnly(ctxz.osy, old, new)) { try std.Io.Dir.renamePreserve(cwdz, nold, cwdz, nnew, ctxz.iozz); return; }
const temp = try std.fmt.allocPrint(ctxz.allo, "{s}.rn-{s}", .{ old, tag });
if (ctxz.exists(temp)) return Erro.TempExists;
const ntmp = try ctxz.nati(temp);
try std.Io.Dir.renamePreserve(cwdz, nold, cwdz, ntmp, ctxz.iozz);
std.Io.Dir.renamePreserve(cwdz, ntmp, cwdz, nnew, ctxz.iozz) catch |err| {
std.Io.Dir.renamePreserve(cwdz, ntmp, cwdz, nold, ctxz.iozz) catch {};
return err;
};
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
