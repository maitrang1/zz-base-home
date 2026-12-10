// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Copy new Zalo message lines into our cleaned DB, exactly once, source never touched
// Flo: open source read-only > schema 2? > fingerprint matches? > read cursor > per batch: select lines after cursor > clean > gate > upsert (cars: + price, km, year fields) > cursor + commit
// I/O: za-zalo-mess st-mess-rawz.db (read-only, vers.rowi cursor) > te-text-clea(-cars).db (one transaction per batch); dry-run writes nothing
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const clea = @import("st-clea-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dicz = @import("st-teen-dict.zig"); const pipe = @import("ru-text-pipe.zig"); const gate = @import("ru-sync-gate.zig"); const hash = @import("ru-sync-hash.zig"); const ex = @import("ru-extr-main.zig"); const nk = @import("ru-nich-kind.zig"); const nch = @import("cf-nich-load.zig");
const CF = .{ .schv = 2, .sel = "SELECT rowi, acct, thre_iden, mess_iden, vers, from_iden, from_name, time_sent, kind, text FROM vers WHERE rowi > ? ORDER BY rowi LIMIT ?;", .kcur = "rowi", .khsh = "cfgh", .kprf = "prof", .recl = "recl" };
pub const Repo = struct { prof: []const u8, live: bool, lines: u32 = 0, kept: u32 = 0, recl: u32 = 0, skip_empty: u32 = 0, skip_gate: u32 = 0, skip_big: u32 = 0, changed: u32 = 0, ext: u32 = 0, warn: u32 = 0, from_rowi: i64 = 0, to_rowi: i64 = 0, out: []const u8 = "" };
pub const Args = struct { allo: std.mem.Allocator, iozz: std.Io, srcz: [:0]const u8, outz: [:0]const u8, conf: cfgz.Conf, dict: *const dicz.Dict, nich: ?nk.Pick, live: bool };
const Ctx = struct { a: Args, sel: *sq.Stmt, out: ?*clea.Out, repo: *Repo, aren: *std.heap.ArenaAllocator, gat: gate.Gate, cursor: i64 };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn profPeek(outz: [:0]const u8, prof: []const u8) !void { var dbz = sq.Db.openRo(outz) catch return error.OutSchema; defer dbz.close(); var stm = dbz.prep("SELECT valu FROM metz WHERE keyz='prof';") catch return; defer stm.fini(); if (!try stm.step()) return; if (!std.mem.eql(u8, stm.colText(0), prof)) return error.CfgChanged; }
fn metCheck(allo: std.mem.Allocator, out: *clea.Out, hexz: []const u8, prof: []const u8, live: bool) !void { const oldp = try out.metGet(allo, CF.kprf); if (oldp.len > 0 and !std.mem.eql(u8, oldp, prof)) return error.CfgChanged; const old = try out.metGet(allo, CF.khsh); if (old.len == 0) { if (live) { try out.metSet(CF.khsh, hexz); try out.metSet(CF.kprf, prof); } return; } if (!std.mem.eql(u8, old, hexz)) return error.CfgChanged; }
fn rowDo(cx: *Ctx) !void { const sel = cx.sel; const repo = cx.repo; const conf = cx.a.conf; _ = cx.aren.reset(.retain_capacity); const allo = cx.aren.allocator(); const rowi = sel.colInt(0); cx.cursor = rowi; repo.to_rowi = rowi; repo.lines += 1;
const row0: clea.Row = .{ .acct = sel.colText(1), .thre = sel.colText(2), .mess = sel.colText(3), .rowi = rowi, .vers = sel.colText(4), .from_iden = sel.colText(5), .from_name = sel.colText(6), .time_sent = sel.colInt(7), .kind = sel.colText(8), .text = "", .chgd = false }; const text = sel.colText(9);
if (std.mem.eql(u8, row0.vers, CF.recl) or std.mem.eql(u8, row0.kind, CF.recl)) { const hit = if (cx.a.live) try cx.out.?.reclMark(row0) else true; if (hit) repo.recl += 1 else repo.skip_empty += 1; return; }
if (text.len == 0) { repo.skip_empty += 1; return; } if (text.len > conf.text_byte_maxz) { repo.skip_big += 1; return; } const res = try pipe.cleaRun(allo, conf, cx.a.dict, text); if (res.text.len == 0) { repo.skip_empty += 1; return; }
if (cx.a.nich != null and !try gate.pass(cx.gat, allo, row0.thre, res.text)) { const known = if (cx.out) |oo| try oo.has(row0) else false; if (!known) { repo.skip_gate += 1; return; } }
var row = row0; row.text = res.text; row.chgd = res.changed; if (cx.a.live) try cx.out.?.upsert(row);
if (cx.a.nich) |pik| { const fld = try nk.fieldsOf(allo, pik.kind, res.text); if (ex.hasAny(fld)) repo.ext += 1; if (fld.warn != 0) repo.warn += 1; if (cx.a.live) try cx.out.?.extrUp(row, fld); }
repo.kept += 1; if (res.changed) repo.changed += 1; }
fn batchDo(cx: *Ctx) !u32 { cx.sel.reset(); try cx.sel.bindInt(1, cx.cursor); try cx.sel.bindInt(2, cx.a.conf.sync_batch); var nrow: u32 = 0; while (try cx.sel.step()) { nrow += 1; try rowDo(cx); } if (nrow > 0 and cx.a.live) { var buf: [24]u8 = undefined; try cx.out.?.metSet(CF.kcur, try std.fmt.bufPrint(&buf, "{d}", .{cx.cursor})); } return nrow; }
fn maxRowi(src: *sq.Db) !i64 { var stm = try src.prep("SELECT COALESCE(MAX(rowi), 0) FROM vers;"); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn syncRun(a: Args) !Repo { var src = sq.Db.openRo(a.srcz) catch return error.NoSource; defer src.close(); const verz = src.verGet() catch return error.SrcSchema; if (verz != CF.schv) return error.SrcSchema;
const prof: []const u8 = if (a.nich) |pik| pik.idz else "all"; const shp: clea.Shap = if (a.nich) |pik| (if (pik.kind == .pric) .pric else .full) else .full; var hexb: [16]u8 = undefined; const hexz = hash.hexOf(&hexb, hash.cfgHash(a.conf, a.dict, a.nich)); var repo: Repo = .{ .prof = prof, .live = a.live, .out = a.outz };
if (a.live and fileHas(a.iozz, a.outz)) try profPeek(a.outz, prof);
var outo: ?clea.Out = null; defer if (outo) |*oo| oo.close(); if (a.live) { outo = try clea.Out.openAs(a.allo, a.outz, shp); } else if (fileHas(a.iozz, a.outz)) { outo = clea.Out.openRoAs(a.outz, shp) catch return error.OutSchema; }
var cursor: i64 = 0; if (outo) |*oo| { try metCheck(a.allo, oo, hexz, prof, a.live); const cur = try oo.metGet(a.allo, CF.kcur); if (cur.len > 0) cursor = std.fmt.parseInt(i64, cur, 10) catch return error.OutSchema; }
if (cursor > try maxRowi(&src)) return error.SrcReset; repo.from_rowi = cursor; repo.to_rowi = cursor; var sel = try src.prep(CF.sel); defer sel.fini(); var aren = std.heap.ArenaAllocator.init(a.allo); defer aren.deinit();
var cx: Ctx = .{ .a = a, .sel = &sel, .out = if (outo) |*oo| oo else null, .repo = &repo, .aren = &aren, .gat = if (a.nich) |pik| try gate.gateMake(a.allo, pik.cfg.thre, try nch.gateWords(a.allo, pik.cfg)) else .{ .thre = &.{}, .words = &.{} }, .cursor = cursor };
while (true) { if (a.live) try cx.out.?.begin(); const nrow = batchDo(&cx) catch |err3| { if (a.live) cx.out.?.rollback(); return err3; }; if (a.live) try cx.out.?.commit(); if (nrow < a.conf.sync_batch) break; } return repo; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
