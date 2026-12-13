// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: draf: every pm-prod-mast product in stat_list gets one copy (title, caption) per channel, from the rule templates; a product that leaves stat_list has its copy dropped (kept, marked); one transaction
// Flo: pm facts > our rows > per product + channel: same fingerprint = skip · else rule draft > new version > unseen current rows dropped > commit (live) or rollback (dry-run)
// I/O: Ctx (paths, conf, niche, live, cap, clock) > Resu counts; writes our DB only with live; sources read-only
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const drft = @import("ru-copy-draf.zig"); const pr = @import("st-prod-read.zig"); const sp = @import("st-spec-read.zig"); const st = @import("st-copy-sqli.zig");
const CF = .{ .memz = ":memory:" };
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, nich: []const u8, live: bool, maxz: ?u32 = null, nowz: i64 };
pub const Resu = struct { nich: []const u8 = "", prod: usize = 0, scop: usize = 0, thin: usize = 0, chan: usize = 0, same: usize = 0, made: usize = 0, upda: usize = 0, drop: usize = 0, capd: bool = false, out: []const u8 = "" };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn inList(list: []const []const u8, word: []const u8) bool { for (list) |one| { if (std.mem.eql(u8, one, word)) return true; } return false; }
fn eq(one: []const u8, two: []const u8) bool { return std.mem.eql(u8, one, two); }
fn sameText(old: st.Row, row: st.Row) bool { return eq(old.titl, row.titl) and eq(old.capt, row.capt) and eq(old.scri, row.scri) and eq(old.stat, "curr"); }
// one product + channel; returns true when this product needed a write
fn oneChan(ctx: *const Ctx, out: *st.Out, nich: cfgz.Nich, name: []const u8, chan: cfgz.Chan, fact: tmpl.Fact, old: ?st.Row, resu: *Resu) !bool { const hash = try drft.hashOf(ctx.allo, nich, chan, fact);
if (old) |o| { if (eq(o.stat, "curr") and eq(o.hash, hash)) { resu.same += 1; return false; } }
const rule = try drft.drafOf(ctx.allo, nich, chan, fact); const row: st.Row = .{ .priv = fact.priv, .chan = name, .publ = fact.publ, .vers = if (old) |o| o.vers + 1 else 1, .hash = hash, .titl = rule.titl, .capt = rule.capt, .scri = rule.scri, .made = if (old) |o| o.made else ctx.nowz, .updt = ctx.nowz };
if (old) |o| { if (sameText(o, row)) { if (!eq(o.hash, row.hash)) try out.mark(row, ctx.nowz); resu.same += 1; return false; } }
try out.put(row); if (old == null) resu.made += 1 else resu.upda += 1; return true; }
pub fn drafRun(ctx: Ctx) !Resu { const nich = try cfgz.nichFind(ctx.conf, ctx.nich); var resu: Resu = .{ .nich = ctx.nich, .out = ctx.dirs.outz, .chan = nich.chan_list.map.count() }; var pmdb = try pr.prodOpen(ctx.iozz, ctx.dirs.prdz, ctx.nich); const fact = blkz: { defer pmdb.close(); break :blkz try pr.factList(ctx.allo, &pmdb); }; try sp.attach(ctx.allo, ctx.iozz, ctx.dirs.spcz, fact); resu.prod = fact.len; const yeat = tmpl.yearTop(ctx.nowz);
const have = fileHas(ctx.iozz, ctx.dirs.outz); if (ctx.live) try std.Io.Dir.cwd().createDirPath(ctx.iozz, ctx.dirs.data); var out = try st.Out.open(ctx.allo, if (ctx.live or have) ctx.dirs.outz else CF.memz, ctx.nich); defer out.close(); try out.begin(); errdefer out.rollback(); const rows = try out.loadAll(ctx.allo); const capz = ctx.maxz orelse ctx.conf.draf_maxz;
var seen: std.StringHashMapUnmanaged(void) = .empty; var wrot: usize = 0; for (fact) |one| { if (!inList(nich.stat_list, one.stat)) continue; resu.scop += 1; if (tmpl.thin(one, yeat)) { resu.thin += 1; continue; } var iter = nich.chan_list.map.iterator(); var hitz = false; while (iter.next()) |item| { const keyz = try st.keyOf(ctx.allo, one.priv, item.key_ptr.*); try seen.put(ctx.allo, keyz, {}); if (wrot >= capz) { resu.capd = true; continue; } if (try oneChan(&ctx, &out, nich, item.key_ptr.*, item.value_ptr.*, one, rows.get(keyz), &resu)) hitz = true; } if (hitz) wrot += 1; }
var itr = rows.iterator(); while (itr.next()) |item| { const row = item.value_ptr.*; if (!eq(row.stat, "curr") or seen.contains(item.key_ptr.*)) continue; try out.drop(row, ctx.nowz); resu.drop += 1; }
if (ctx.live) try out.commit() else out.rollback(); return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
