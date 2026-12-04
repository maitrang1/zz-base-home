// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check every chosen citation once, build result rows
// Flo: filter by --only and --site > get page > find name, address, phone > compare with the wanted ones > row with verdict and why > exit code from all rows
// I/O: Fetc + Conf + cites Load + filters (caller) > Rowz list (arena owned); found text cut to 200 bytes
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const cite = @import("ru-cite-load.zig"); const fetc = @import("nt-page-fetc.zig"); const pars = @import("ru-page-pars.zig"); const napc = @import("ru-napz-comp.zig");
const CF = .{ .cut = 200 };
pub const Rowz = struct { loca: []const u8, site: []const u8, urlz: []const u8, stat: []const u8, code: u16 = 0, from: []const u8 = "", name: []const u8 = "", addr: []const u8 = "", phon: []const u8 = "", nsim: u32 = 0, asim: u32 = 0, gnam: []const u8 = "", gadr: []const u8 = "", gphn: []const u8 = "", mesg: []const u8 = "" };
pub fn cutz(text: []const u8) []const u8 { if (text.len <= CF.cut) return text; var endz: usize = CF.cut; while (endz > 0 and (text[endz] & 0xC0) == 0x80) endz -= 1; return text[0..endz]; }
pub fn pick(cites: []const cite.Cite, only: []const u8, site: []const u8, outp: *std.ArrayList(cite.Cite), allo: std.mem.Allocator) !void { for (cites) |each| { if (only.len > 0 and !std.mem.eql(u8, each.loca, only)) continue; if (site.len > 0 and !std.mem.eql(u8, each.site, site)) continue; try outp.append(allo, each); } }
pub fn checkOne(allo: std.mem.Allocator, conf: cfgz.Conf, want: cite.Napz, each: cite.Cite, page: fetc.Page) !Rowz { var row: Rowz = .{ .loca = each.loca, .site = each.site, .urlz = each.urlz, .stat = @tagName(page.kind), .code = page.code, .mesg = page.mesg }; if (page.kind != .okay) return row; const napg = try pars.parse(allo, page.body, cfgz.siteFind(conf, each.site)); const cmpz = try napc.comp(allo, conf, want, napg);
row.stat = napc.statOf(cmpz); row.from = napg.from; row.name = @tagName(cmpz.name); row.addr = @tagName(cmpz.addr); row.phon = @tagName(cmpz.phon); row.nsim = cmpz.nsim; row.asim = cmpz.asim; row.gnam = cutz(napg.name); row.gadr = cutz(napg.addr); row.gphn = cutz(napg.phon); if (napg.from.len == 0) row.mesg = "no name, address or phone found on the page; add a site rule in site_list"; return row; }
pub fn runz(allo: std.mem.Allocator, ftcz: *fetc.Fetc, conf: cfgz.Conf, lodz: cite.Load, chos: []const cite.Cite) ![]Rowz { var rows: std.ArrayList(Rowz) = .empty; for (chos) |each| { const want = cite.napFind(lodz.naps, each.loca) orelse continue; const page = try ftcz.get(each.loca, each.site, each.urlz); try rows.append(allo, try checkOne(allo, conf, want, each, page)); } return rows.items; }
pub fn exitOf(rows: []const Rowz) u8 { var code: u8 = 0; for (rows) |row| { if (std.mem.eql(u8, row.stat, "fail")) return 1; if (std.mem.eql(u8, row.stat, "blok")) code = 4; if (code == 0 and (std.mem.eql(u8, row.stat, "diff") or std.mem.eql(u8, row.stat, "miss"))) code = 3; } return code; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
