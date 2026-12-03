// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: cites: check the cites file, show what it audits
// Flo: load cites file > one line per business and per citation (saved page there or not) > problems last > exit 3 if any
// I/O: Ctxz (caller) > stdout text or one JSON object; exit 0 or 3
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cite = @import("ru-cite-load.zig");
const Napr = struct { loca: []const u8, name: []const u8, addr: []const u8, phon: []const u8 };
const Citr = struct { loca: []const u8, site: []const u8, host: []const u8, rule: bool, page_saved: bool };
const Outp = struct { fetch: []const u8, naps: []const Napr, cites: []const Citr, problems: []const cite.Prob };
pub fn loadOrBad(ctx2: *const ctx3.Ctxz) !cite.Load { const path = try ctx3.citePath(ctx2); return (try cite.load(ctx2.allo, ctx2.iozz, ctx2.conf, path)) orelse { logz.logz("cite", .erro, "cites file not found", path, "create it as shown in HOW-TO"); return error.BadCite; }; }
pub fn pageHave(ctx2: *const ctx3.Ctxz, loca: []const u8, site: []const u8) bool { const name = std.fmt.allocPrint(ctx2.allo, "{s}-{s}.html", .{ loca, site }) catch return false; const dirz = ctx3.pageDirz(ctx2) catch return false; const path = std.fs.path.join(ctx2.allo, &.{ dirz, name }) catch return false; _ = std.Io.Dir.cwd().statFile(ctx2.iozz, path, .{}) catch return false; return true; }
pub fn runzCite(ctx2: *ctx3.Ctxz) !u8 { const lodz = try loadOrBad(ctx2); const allo = ctx2.allo; var naps: std.ArrayList(Napr) = .empty; var cits: std.ArrayList(Citr) = .empty; var plai: std.ArrayList(u8) = .empty; const filz = std.mem.eql(u8, ctx2.conf.fetc_pick_main, "file");
for (lodz.naps) |napz| { try naps.append(allo, .{ .loca = napz.loca, .name = napz.name, .addr = napz.addr, .phon = napz.phon }); try plai.print(allo, "nap | {s} | {s} | {s} | {s}\n", .{ napz.loca, napz.name, napz.addr, napz.phon }); }
for (lodz.cites) |each| { const row: Citr = .{ .loca = each.loca, .site = each.site, .host = cite.hostOf(each.urlz), .rule = @import("cf-conf-load.zig").siteFind(ctx2.conf, each.site) != null, .page_saved = pageHave(ctx2, each.loca, each.site) }; try cits.append(allo, row); try plai.print(allo, "cite | {s} | {s} | {s} | site rule {s}{s}\n", .{ row.loca, row.site, row.host, if (row.rule) "yes" else "no", if (!filz) "" else if (row.page_saved) " | page saved" else " | page not saved" }); }
for (lodz.probs) |prob| try plai.print(allo, "bad | {s} | {s}\n", .{ prob.what, prob.mesg }); try plai.print(allo, "businesses {d} | citations {d} | bad {d} | fetch {s}", .{ lodz.naps.len, lodz.cites.len, lodz.probs.len, ctx2.conf.fetc_pick_main }); const outp: Outp = .{ .fetch = ctx2.conf.fetc_pick_main, .naps = naps.items, .cites = cits.items, .problems = lodz.probs }; try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outp, plai.items)); return if (lodz.probs.len > 0) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
