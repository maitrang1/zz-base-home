// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command build: render the site, write it only with --live
// Flo: load site > lock when live > build all > print counts > exit 0
// I/O: Ctxz (caller) > files under out folder (live) + summary lines or one JSON object
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const site = @import("st-site-load.zig"); const buil = @import("ru-site-buil.zig"); const lock = @import("ru-lock-main.zig");
const Sumz = struct { dry_run: bool, out_dirz: []const u8, langs: usize, pages: usize, posts: usize, sitemap_urls: usize, pages_404: usize, assets: usize, files: usize, bytes: usize };
pub fn runzBuil(ctx2: *ctx3.Ctxz) !u8 { var st = try site.siteLoad(ctx2.allo, ctx2.iozz, ctx2.root, ctx2.conf, ctx2.args.lang); st.live = ctx2.args.live; var lckz: ?lock.Lock = null; if (st.live) lckz = try lock.take(ctx2.allo, ctx2.iozz, ctx2.dirz); defer if (lckz) |*lval| lval.release();
const rep = try buil.buildAll(&st, .{ .outz = ctx2.outz, .secr = ctx2.secr, .today = ctx2.today, .core = ctx2.args.core, .slug = ctx2.args.slug }); const sumz: Sumz = .{ .dry_run = !st.live, .out_dirz = ctx2.outz, .langs = st.active.len, .pages = rep.pgz, .posts = rep.blg, .sitemap_urls = rep.mapz, .pages_404 = rep.p404, .assets = rep.asst, .files = rep.writ, .bytes = rep.byts };
if (ctx2.args.json) { try ctx3.outLin(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, sumz, .{})); } else { try ctx3.outLin(ctx2, try std.fmt.allocPrint(ctx2.allo, "{s} {d} langs: {d} pages + {d} posts, sitemap {d} urls, 404 {d}, assets {d} -> {d} files, {d} bytes, out {s}", .{ if (st.live) "built" else "dry-run (nothing written; add --live)", sumz.langs, sumz.pages, sumz.posts, sumz.sitemap_urls, sumz.pages_404, sumz.assets, sumz.files, sumz.bytes, sumz.out_dirz })); } return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
