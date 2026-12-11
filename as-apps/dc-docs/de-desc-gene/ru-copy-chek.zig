// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: chek: full read-only recount against pm-prod-mast: every product in stat_list has current copy per channel with today's fingerprint, within the caps, and no current copy is left for a product out of scope
// Flo: pm facts + our rows > per product + channel: miss / stal / long > per current row: orph > up to 20 findings listed, all counted
// I/O: paths + conf + niche (caller) > Chek (counts + findings); never writes
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const drft = @import("ru-copy-draf.zig"); const capt = @import("ru-copy-capt.zig"); const pr = @import("st-prod-read.zig"); const sp = @import("st-spec-read.zig"); const st = @import("st-copy-sqli.zig");
const CF = .{ .show = 20 };
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, dirs: dirs.Dirs, conf: cfgz.Conf, nich: []const u8, nowz: i64 };
pub const Find = struct { kind: []const u8, iden: []const u8, chan: []const u8 };
pub const Chek = struct { nich: []const u8 = "", built: bool = false, prod: usize = 0, scop: usize = 0, thin: usize = 0, curr: usize = 0, miss: usize = 0, find: []const Find = &.{} };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn inList(list: []const []const u8, word: []const u8) bool { for (list) |one| { if (std.mem.eql(u8, one, word)) return true; } return false; }
fn addz(allo: std.mem.Allocator, outp: *std.ArrayList(Find), chk: *Chek, kind: []const u8, iden: []const u8, chan: []const u8) !void { chk.miss += 1; if (outp.items.len < CF.show) try outp.append(allo, .{ .kind = kind, .iden = iden, .chan = chan }); }
fn overCap(row: st.Row, chan: cfgz.Chan) bool { return tmpl.cpLen(row.titl) > chan.titl_maxz or tmpl.cpLen(row.capt) > chan.capt_maxz or tmpl.cpLen(row.scri) > chan.scri_maxz; }
pub fn chekRun(ctx: Ctx) !Chek { const nich = try cfgz.nichFind(ctx.conf, ctx.nich); var chk: Chek = .{ .nich = ctx.nich, .built = fileHas(ctx.iozz, ctx.dirs.outz) }; var pmdb = try pr.prodOpen(ctx.iozz, ctx.dirs.prdz, ctx.nich); const fact = blkz: { defer pmdb.close(); break :blkz try pr.factList(ctx.allo, &pmdb); }; try sp.attach(ctx.allo, ctx.iozz, ctx.dirs.spcz, fact); chk.prod = fact.len; const yeat = tmpl.yearTop(ctx.nowz);
var rows: std.StringHashMapUnmanaged(st.Row) = .empty; if (chk.built) rows = try st.rowsOf(ctx.allo, ctx.dirs.outz); var outp: std.ArrayList(Find) = .empty; var want: std.StringHashMapUnmanaged(void) = .empty;
for (fact) |one| { if (!inList(nich.stat_list, one.stat)) continue; chk.scop += 1; if (tmpl.thin(one, yeat)) { chk.thin += 1; continue; } var iter = nich.chan_list.map.iterator(); while (iter.next()) |item| { const keyz = try st.keyOf(ctx.allo, one.priv, item.key_ptr.*); try want.put(ctx.allo, keyz, {}); const row = rows.get(keyz) orelse { try addz(ctx.allo, &outp, &chk, "miss", one.publ, item.key_ptr.*); continue; }; if (!std.mem.eql(u8, row.stat, "curr")) { try addz(ctx.allo, &outp, &chk, "miss", one.publ, item.key_ptr.*); continue; } if (!std.mem.eql(u8, row.hash, try drft.hashOf(ctx.allo, nich, item.value_ptr.*, one))) try addz(ctx.allo, &outp, &chk, "stal", one.publ, item.key_ptr.*); if (overCap(row, item.value_ptr.*)) try addz(ctx.allo, &outp, &chk, "long", one.publ, item.key_ptr.*); if (try capt.captDupl(ctx.allo, row.titl, row.capt)) try addz(ctx.allo, &outp, &chk, "dupl", one.publ, item.key_ptr.*); } }
var itr = rows.iterator(); while (itr.next()) |item| { const row = item.value_ptr.*; if (!std.mem.eql(u8, row.stat, "curr")) continue; chk.curr += 1; if (!want.contains(item.key_ptr.*)) try addz(ctx.allo, &outp, &chk, "orph", row.publ, row.chan); } chk.find = outp.items; return chk; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
