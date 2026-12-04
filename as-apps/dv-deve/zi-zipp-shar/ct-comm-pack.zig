// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: pack command: zip a folder into <data>/share-zip/<name>.zip, one wrapper folder <name>/ inside; blocked by findings
// Flo: chek > findings = print + exit 3 > dry-run prints plan > live: read files, add to zip (stored), size limit, move an old zip aside, write atomically
// I/O: folder path (+ --out file) + --live > the zip; same files give the same bytes
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const chk = @import("ru-pack-chek.zig"); const fwri = @import("st-file-asid.zig"); const lock = @import("ru-lock-main.zig"); const zipw = @import("ru-pack-zipw.zig"); const stag = @import("ct-comm-stag.zig");
fn modeOf(byte: []const u8) u32 { return if (byte.len >= 2 and byte[0] == '#' and byte[1] == '!') 0o755 else 0o644; }
pub fn runzPack(ctx2: *ctx3.Ctxz) !u8 { const srcz = ctx2.args.pthz; if (srcz.len == 0) return error.NoFold; const res = try chk.chek(ctx2.allo, ctx2.iozz, srcz, ctx2.conf); const name = stag.nameOf(srcz); const outz = if (ctx2.args.outz.len > 0) ctx2.args.outz else try std.fmt.allocPrint(ctx2.allo, "{s}/{s}.zip", .{ ctx2.shar, name }); try stag.findLines(ctx2, res);
if (res.finds.len > 0) { try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "blocked: {d} findings in {s}; swap each for a fake sample in the staged copy, then pack again", .{ res.finds.len, name })); return error.Finding; }
if (res.total > @as(u64, ctx2.conf.zipp_maxm) * 1024 * 1024) return error.TooBigg;
if (!ctx2.args.live) { try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "dry-run (nothing written; add --live) pack {s}: {d} files, {d} bytes, {d} skipped -> {s}", .{ name, res.plan.items.len, res.total, res.plan.skips.len, outz })); return 0; }
var lckz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer lckz.release(); var zw = zipw.Zipw.init(ctx2.allo); const lim: usize = @as(usize, ctx2.conf.file_maxm) * 1024 * 1024; for (res.plan.items) |itm| { const from = try std.fs.path.join(ctx2.allo, &.{ srcz, itm.rela }); const byte = try std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, from, ctx2.allo, .limited(lim)); try zw.add(try std.fmt.allocPrint(ctx2.allo, "{s}/{s}", .{ name, itm.rela }), byte, zipw.unixAttr(modeOf(byte))); }
const zipb = try zw.finish(); if (zipb.len > @as(usize, ctx2.conf.zipp_maxm) * 1024 * 1024) return error.TooBigg; if (fwri.have(ctx2.iozz, outz)) _ = try fwri.moveAside(ctx2.allo, ctx2.iozz, ctx2.dirz, outz); try fwri.writeP(ctx2.iozz, ctx2.allo, outz, zipb);
try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "packed {s}: {d} files, {d} bytes to {s}; next: zi-zipp-shar list \"{s}\"", .{ name, res.plan.items.len, zipb.len, outz, outz })); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
