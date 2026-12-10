// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: list and view commands: one line per creator with score and verdict, one creator card
// Flo: open read-only > filters > page > print lines or JSON
// I/O: Ctxz (caller) > text or JSON on stdout, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const erro = @import("er-erro-type.zig"); const msto = @import("st-scor-fake.zig"); const vali = @import("ru-scor-vali.zig");
const Lout = struct { count: usize, rows: []const msto.Fake };
const VERD = [_][]const u8{ "clea", "warn", "risk", "unkn" };
fn lineOf(allo: std.mem.Allocator, fak: msto.Fake) ![]const u8 { return std.fmt.allocPrint(allo, "{s}:{s} | score {d} | {s} | rules {d} | foll {d} | {s}", .{ fak.plat, fak.hand, fak.scor, fak.verd, fak.know, fak.foll, if (fak.reas.len == 0) "-" else fak.reas }); }
fn sortOf(text: []const u8) !msto.Sort { if (text.len == 0) return .last; inline for (@typeInfo(msto.Sort).@"enum".field_names) |nmzz| { if (std.mem.eql(u8, text, nmzz)) return @field(msto.Sort, nmzz); } return error.BadSort; }
fn verdOf(text: []const u8) ![]const u8 { if (text.len == 0) return ""; for (VERD) |item| { if (std.mem.eql(u8, item, text)) return item; } return erro.usag("--verd must be clea, warn, risk or unkn, got", text); }
pub fn runzList(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; const conf = ctx2.conf; if (args.sele.len > 0) return erro.usag("list takes no word, got", args.sele); const filt: msto.Filt = .{ .plat = if (args.plat.len > 0) try vali.platCano(conf, args.plat) else "", .verd = try verdOf(args.verd) }; const sort = try sortOf(args.sort); const lim = @min(args.limz orelse conf.list_rows_dflt, conf.list_rows_maxz);
var dbzz = try ctx3.readOpen(ctx2); defer dbzz.close(); const found = try msto.page(&dbzz, allo, filt, sort, lim, args.skip); var plai: std.ArrayList(u8) = .empty; try plai.appendSlice(allo, try std.fmt.allocPrint(allo, "list | sort {s} | rows {d}", .{ if (args.sort.len == 0) "last" else args.sort, found.len }));
for (found) |fak| { try plai.append(allo, '\n'); try plai.appendSlice(allo, try lineOf(allo, fak)); } try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, Lout{ .count = found.len, .rows = found }, plai.items)); return 0; }
pub fn runzView(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; if (args.sele.len == 0) return erro.usag("view needs", "plat:hand, e.g. tiktok:ann"); const sele = try vali.seleParse(allo, ctx2.conf, args.sele); var dbzz = try ctx3.readOpen(ctx2); defer dbzz.close(); const fak = (try msto.getKey(&dbzz, allo, sele.plat, sele.hand)) orelse return error.NotFound;
const plai = try std.fmt.allocPrint(allo, "{s}\nfoll {d} folg {d} post {d} acct {d} like {d} comm {d} uniq {d} spam {d} grow {d} bio {d} pic {d}{s}{s}", .{ try lineOf(allo, fak), fak.foll, fak.folg, fak.post, fak.acct, fak.like, fak.comm, fak.uniq, fak.spam, fak.grow, fak.bio, fak.pic, if (fak.note.len > 0) " | note " else "", fak.note }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, fak, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN==============
