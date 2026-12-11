// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Publish the landing pages the way blog posts are published, one folder per language
// Flo: source/pages (en) + source/pages-i18n/<lang> > per language: its own file, else the en one > canonical + hreflang > write
// I/O: Site + out folder (caller) > [lang/]pages/<slug>/index.html, count of files
// ===================================================================
const std = @import("std"); const site = @import("st-site-load.zig"); const asmb = @import("ru-page-asmb.zig");
pub const PREF = "pages/";
pub fn pageSlug(allo: std.mem.Allocator, slug: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}{s}/", .{ PREF, slug }); }
fn own(st: *const site.Site, code: []const u8, slug: []const u8) bool { for (st.pages) |pgz| { if (std.mem.eql(u8, pgz.lang, code) and std.mem.eql(u8, pgz.slug, slug)) return true; } return false; }
// a page shows in a language when it is that language's file, or the en original with no translation there
pub fn shows(st: *const site.Site, code: []const u8, pgz: site.Pgz) bool { if (std.mem.eql(u8, pgz.lang, code)) return true; return std.mem.eql(u8, pgz.lang, "en") and !own(st, code, pgz.slug); }
pub fn hasLand(st: *const site.Site, code: []const u8) bool { for (st.pages) |pgz| { if (shows(st, code, pgz)) return true; } return false; }
pub fn hasPage(st: *const site.Site, code: []const u8, slug: []const u8) bool { return own(st, code, slug) or own(st, "en", slug); }
fn alts(st: *const site.Site, allo: std.mem.Allocator, slug: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; const rela = try pageSlug(allo, slug); var dflt: []const u8 = ""; for (st.active) |lang| { if (!hasPage(st, lang.code, slug)) continue; if (dflt.len == 0 or std.mem.eql(u8, lang.code, "en")) dflt = lang.code; try outp.appendSlice(allo, try std.fmt.allocPrint(allo, "<link rel=\"alternate\" hreflang=\"{s}\" href=\"{s}{s}\">\n", .{ lang.code, st.conf.site_urlz, try asmb.langPath(allo, lang.code, rela) })); } if (dflt.len > 0) try outp.appendSlice(allo, try std.fmt.allocPrint(allo, "<link rel=\"alternate\" hreflang=\"x-default\" href=\"{s}{s}\">\n", .{ st.conf.site_urlz, try asmb.langPath(allo, dflt, rela) })); return outp.items; }
// a page that names its own canonical is left as it is
fn headInj(st: *const site.Site, allo: std.mem.Allocator, htm: []const u8, code: []const u8, slug: []const u8) ![]const u8 { if (std.ascii.findIgnoreCase(htm, "rel=\"canonical\"") != null) return htm; const at = std.ascii.findIgnoreCase(htm, "</head>") orelse return htm; const link = try std.fmt.allocPrint(allo, "<link rel=\"canonical\" href=\"{s}{s}\">\n{s}", .{ st.conf.site_urlz, try asmb.langPath(allo, code, try pageSlug(allo, slug)), try alts(st, allo, slug) }); return std.mem.concat(allo, u8, &.{ htm[0..at], link, htm[at..] }); }
pub fn writeAll(st: *site.Site, outz: []const u8) !usize { var cnt: usize = 0; for (st.active) |lang| { for (st.pages) |pgz| { if (!shows(st, lang.code, pgz)) continue; var arez = std.heap.ArenaAllocator.init(st.allo); defer arez.deinit(); const allo = arez.allocator(); const dirz = try asmb.langOutz(allo, outz, lang.code); try site.put(st, allo, try std.fs.path.join(allo, &.{ dirz, "pages", pgz.slug, "index.html" }), try headInj(st, allo, pgz.html, lang.code, pgz.slug)); cnt += 1; } } return cnt; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
