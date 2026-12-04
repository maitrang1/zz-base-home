// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: is the translate server up, how many languages and posts (read only)
// Flo: GET /health > langs.json > count source/blogs/*.md > one line or JSON
// I/O: Ctxz > stdout; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const site = @import("ru-tran-site.zig"); const nllb = @import("nt-nllb-clnt.zig");
fn postCnt(ctx2: *ctx3.Ctxz) usize { const dirz = std.fmt.allocPrint(ctx2.allo, "{s}/source/blogs", .{ctx2.site}) catch return 0; var dir = std.Io.Dir.cwd().openDir(ctx2.iozz, dirz, .{ .iterate = true }) catch return 0; defer dir.close(ctx2.iozz); var itr = dir.iterate(); var cnt: usize = 0; while (itr.next(ctx2.iozz) catch null) |ent| { if (ent.kind == .file and std.mem.endsWith(u8, ent.name, ".md")) cnt += 1; } return cnt; }
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { const clnt: nllb.Clnt = .{ .iozz = ctx2.iozz, .base = ctx2.conf.serv_urlz, .tmom = ctx2.conf.reqs_tmom, .trys = 1 }; const upzz = nllb.health(ctx2.allo, clnt); var args2 = ctx2.args; args2.lang = ""; args2.limt = 0; const langs = site.langsOf(ctx2.allo, ctx2.iozz, ctx2.site, ctx2.conf, args2) catch &[_]site.Lang{}; var nflo: usize = 0; for (langs) |lng| { if (lng.flor != null) nflo += 1; } const posts = postCnt(ctx2);
if (ctx2.args.json) { try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "{{\"app\":\"tr-tran-blog\",\"version\":\"{s}\",\"server\":{s},\"server_up\":{},\"langs\":{d},\"langs_with_code\":{d},\"posts\":{d},\"site\":{s}}}", .{ ctx3.VERS, try ctx3.jsonStr(ctx2, ctx2.conf.serv_urlz), upzz, langs.len, nflo, posts, try ctx3.jsonStr(ctx2, ctx2.site) })); return 0; }
try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "tr-tran-blog {s}: server {s} {s}, {d} langs ({d} with a FLORES code), {d} posts, site {s}", .{ ctx3.VERS, ctx2.conf.serv_urlz, if (upzz) "up" else "DOWN", langs.len, nflo, posts, ctx2.site })); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
