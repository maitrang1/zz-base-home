// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: list command: print the real contents of a zip as a path list, N levels deep (read only)
// Flo: read zip > entry names > cut at depth > print one path per line (or JSON)
// I/O: zip path (+ --depth N, default list_deep) > stdout; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const tree = @import("ru-pack-tree.zig");
pub fn runzList(ctx2: *ctx3.Ctxz) !u8 { const zpat = ctx2.args.pthz; if (zpat.len == 0) return error.NoZipp; const lim: usize = @as(usize, ctx2.conf.zipp_maxm) * 1024 * 1024; const zipb = std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, zpat, ctx2.allo, .limited(lim)) catch |err3| { if (err3 == error.FileNotFound or err3 == error.IsDir) return error.NoZipp; return err3; }; const nams = try tree.names(ctx2.allo, zipb); const deep = if (ctx2.args.deep > 0) ctx2.args.deep else ctx2.conf.list_deep; const pths = try tree.cutList(ctx2.allo, nams, deep);
if (ctx2.args.json) { var outp: std.ArrayList(u8) = .empty; try outp.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{{\"zip\":{s},\"entries\":{d},\"depth\":{d},\"paths\":[", .{ try ctx3.jsonStr(ctx2, zpat), nams.len, deep })); for (pths, 0..) |pth, idx| { if (idx > 0) try outp.append(ctx2.allo, ','); try outp.appendSlice(ctx2.allo, try ctx3.jsonStr(ctx2, pth)); } try outp.appendSlice(ctx2.allo, "]}"); try ctx3.outLin(ctx2, outp.items); return 0; }
for (pths) |pth| try ctx3.outLin(ctx2, pth); try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "{d} entries, {d} levels deep", .{ nams.len, deep })); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
