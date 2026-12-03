// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Outbox adapter: save the post JSON in a file, no network
// Flo: make the outbox folder > file name from the post key > atomic write > result names the file
// I/O: Vctx + post key + JSON body (caller) > Resu okay with outb/<file>, or fail
// ===================================================================
const std = @import("std"); const base = @import("nt-vend-base.zig"); const atom = @import("ut-file-atom.zig");
fn safeName(allo: std.mem.Allocator, keyz: []const u8) ![]u8 { const outp = try allo.alloc(u8, keyz.len + 5); for (keyz, 0..) |chrz, indx| outp[indx] = if (std.ascii.isAlphanumeric(chrz) or chrz == '-' or chrz == '_') chrz else '-'; @memcpy(outp[keyz.len..], ".json"); return outp; }
pub fn post(vctx: base.Vctx, keyz: []const u8, body: []const u8) base.Resu { const allo = vctx.allo; const leaf = safeName(allo, keyz) catch return base.failOf("outb", "out of memory", false); const dirz = std.fs.path.join(allo, &.{ vctx.dirz, vctx.conf.outb_dire_namz }) catch return base.failOf("outb", "out of memory", false); std.Io.Dir.cwd().createDirPath(vctx.iozz, dirz) catch return base.failOf("outb", "cannot make the outbox folder", false); const path = std.fs.path.join(allo, &.{ dirz, leaf }) catch return base.failOf("outb", "out of memory", false); atom.atomWrit(allo, vctx.iozz, path, body) catch return base.failOf("outb", "cannot write the outbox file", false); return base.okayOf(std.fmt.allocPrint(allo, "{s}/{s}", .{ vctx.conf.outb_dire_namz, leaf }) catch leaf); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
