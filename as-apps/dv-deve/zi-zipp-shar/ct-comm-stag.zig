// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stag command: copy a tool folder to <data>/share-zip/stage/<name>/ without junk files, and report secret-like values
// Flo: chek (walk + scan) > print plan > live: move an old stage aside, copy each kept file
// I/O: folder path + --live > staged copy; dry-run by default; never touches the source folder
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const chk = @import("ru-pack-chek.zig"); const fwri = @import("st-file-asid.zig"); const lock = @import("ru-lock-main.zig");
pub fn nameOf(path: []const u8) []const u8 { return std.fs.path.basename(std.mem.trimEnd(u8, path, "/\\")); }
pub fn findLines(ctx2: *ctx3.Ctxz, res: chk.Chek) !void { for (res.plan.skips) |skp| try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "  skip {s} ({s})", .{ skp.rela, skp.why })); for (res.finds) |fnd| try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "  FIND {s}:{d} {s}", .{ fnd.rela, fnd.line, fnd.rule })); }
pub fn runzStag(ctx2: *ctx3.Ctxz) !u8 { const srcz = ctx2.args.pthz; if (srcz.len == 0) return error.NoFold; const res = try chk.chek(ctx2.allo, ctx2.iozz, srcz, ctx2.conf); const name = nameOf(srcz); const dest = try std.fs.path.join(ctx2.allo, &.{ ctx2.shar, "stage", name }); try findLines(ctx2, res);
if (!ctx2.args.live) { try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "dry-run (nothing written; add --live) stage {s}: {d} files, {d} bytes, {d} skipped, {d} findings -> {s}", .{ name, res.plan.items.len, res.total, res.plan.skips.len, res.finds.len, dest })); return 0; }
var lckz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lckz.release(); if (fwri.have(ctx2.iozz, dest)) _ = try fwri.moveAside(ctx2.allo, ctx2.iozz, ctx2.dirz, dest); for (res.plan.items) |itm| { const from = try std.fs.path.join(ctx2.allo, &.{ srcz, itm.rela }); const toto = try std.fs.path.join(ctx2.allo, &.{ dest, itm.rela }); if (std.fs.path.dirname(toto)) |par| try std.Io.Dir.cwd().createDirPath(ctx2.iozz, par); try std.Io.Dir.cwd().copyFile(from, std.Io.Dir.cwd(), toto, ctx2.iozz, .{}); }
try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "staged {s}: {d} files, {d} findings to {s}; next: zi-zipp-shar pack \"{s}\" --live", .{ name, res.plan.items.len, res.finds.len, dest, dest })); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
