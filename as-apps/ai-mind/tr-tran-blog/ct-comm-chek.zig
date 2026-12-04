// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: chek command: compare each translated post with the English one and list the usual machine-translation damage (read only)
// Flo: read English post > per lang file: missing = MISS, else rules from ru-tran-chek > print FIND/MISS lines or JSON > exit 3 when anything is listed
// I/O: --slug (+ --lang, --json) > stdout; exit 0 clean, 3 findings
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const site = @import("ru-tran-site.zig"); const rchk = @import("ru-tran-chek.zig");
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { const allo = ctx2.allo; const slug = ctx2.args.slug; if (!site.nameOk(slug)) return error.NoPost; const enz = std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, try site.postPath(allo, ctx2.site, slug), allo, .limited(1 << 20)) catch return error.NoPost; const langs = try site.langsOf(allo, ctx2.iozz, ctx2.site, ctx2.conf, ctx2.args); var lines: std.ArrayList([]const u8) = .empty; var jsn: std.ArrayList(u8) = .empty; var nfin: usize = 0; var nmis: usize = 0; var chkd: usize = 0;
for (langs) |lng| { if (lng.flor == null) continue; const trz = std.Io.Dir.cwd().readFileAlloc(ctx2.iozz, try site.outPath(allo, ctx2.site, lng.code, slug), allo, .limited(1 << 20)) catch { nmis += 1; try lines.append(allo, try std.fmt.allocPrint(allo, "MISS {s}", .{lng.code})); continue; }; chkd += 1; const rules = try rchk.chekFile(allo, enz, trz); for (rules) |rul| { nfin += 1; try lines.append(allo, try std.fmt.allocPrint(allo, "FIND {s} {s}", .{ lng.code, rul })); if (jsn.items.len > 0) try jsn.append(allo, ','); try jsn.appendSlice(allo, try std.fmt.allocPrint(allo, "{{\"lang\":\"{s}\",\"rule\":{s}}}", .{ lng.code, try ctx3.jsonStr(ctx2, rul) })); } }
if (ctx2.args.json) { try ctx3.outLin(ctx2, try std.fmt.allocPrint(allo, "{{\"slug\":{s},\"checked\":{d},\"missing\":{d},\"findings\":[{s}]}}", .{ try ctx3.jsonStr(ctx2, slug), chkd, nmis, jsn.items })); } else { for (lines.items) |ln| try ctx3.outLin(ctx2, ln); try ctx3.outLin(ctx2, try std.fmt.allocPrint(allo, "{s}: {d} checked, {d} missing, {d} findings", .{ slug, chkd, nmis, nfin })); }
return if (nfin + nmis > 0) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
