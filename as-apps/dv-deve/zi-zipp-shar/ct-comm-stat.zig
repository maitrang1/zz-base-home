// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: count staged folders and packed zips in the data folder (read only)
// Flo: open share-zip > count *.zip files and the stage/ folders > one line or JSON
// I/O: Ctxz > stdout; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig");
fn countz(ctx2: *ctx3.Ctxz, dirz: []const u8, wantz: std.Io.File.Kind, suff: []const u8) usize { var dir = std.Io.Dir.cwd().openDir(ctx2.iozz, dirz, .{ .iterate = true }) catch return 0; defer dir.close(ctx2.iozz); var itr = dir.iterate(); var cnt: usize = 0; while (itr.next(ctx2.iozz) catch null) |ent| { if (ent.kind == wantz and std.mem.endsWith(u8, ent.name, suff)) cnt += 1; } return cnt; }
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { const zips = countz(ctx2, ctx2.shar, .file, ".zip"); const stgz = countz(ctx2, try std.fs.path.join(ctx2.allo, &.{ ctx2.shar, "stage" }), .directory, ""); if (ctx2.args.json) { try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "{{\"app\":\"zi-zipp-shar\",\"version\":\"{s}\",\"data\":{s},\"zips\":{d},\"staged\":{d}}}", .{ ctx3.VERS, try ctx3.jsonStr(ctx2, ctx2.dirz), zips, stgz })); return 0; } try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "zi-zipp-shar {s}: {d} zips, {d} staged, data {s}", .{ ctx3.VERS, zips, stgz, ctx2.dirz })); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
