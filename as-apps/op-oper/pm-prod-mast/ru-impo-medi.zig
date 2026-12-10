// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: impo photo step: each live product keeps its own copy of up to medi_prod_maxz photos (first by time, one per sha256), copied from mb-medi-bund's files
// Flo: mb photo rows by bundle > per product: its posts' photos, oldest first, new hashes only, until the cap > copyOne > copied or have = medi row; miss / bad = retried next run
// I/O: State + mb rows + dirs (caller) > our photo files + medi rows; dry-run copies nothing
// ===================================================================
const std = @import("std"); const st = @import("ru-impo-stat.zig"); const sr = @import("st-srcz-read.zig"); const mc = @import("ru-medi-copy.zig"); const dirs = @import("cf-dirs-main.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .mebi = 1024 * 1024 };
fn older(_: void, one: sr.Medi, two: sr.Medi) bool { if (one.time != two.time) return one.time < two.time; return std.mem.order(u8, one.hash, two.hash) == .lt; }
pub fn mediAll(s: *st.State, rows: []const sr.Medi, dirz: dirs.Dirs, conf: cfgz.Conf, nich: cfgz.Nich, live: bool) !void { const aa = s.allo; var byb: std.StringHashMapUnmanaged(std.ArrayList(sr.Medi)) = .empty; for (rows) |one| { const got = try byb.getOrPut(aa, one.bund); if (!got.found_existing) got.value_ptr.* = .empty; try got.value_ptr.append(aa, one); }
var have = try s.out.mediKeys(aa); var cntz: std.StringHashMapUnmanaged(u32) = .empty; var kit = have.keyIterator(); while (kit.next()) |key| { const priv = key.*[0 .. std.mem.indexOfScalar(u8, key.*, '/') orelse continue]; const got = try cntz.getOrPut(aa, priv); if (!got.found_existing) got.value_ptr.* = 0; got.value_ptr.* += 1; }
var want: std.StringHashMapUnmanaged(std.ArrayList(sr.Medi)) = .empty; for (s.sighs.items) |one| { const list = byb.get(one.iden) orelse continue; const got = try want.getOrPut(aa, one.priv); if (!got.found_existing) got.value_ptr.* = .empty; try got.value_ptr.appendSlice(aa, list.items); }
const ctx: mc.Ctx = .{ .allo = aa, .iozz = s.iozz, .mbdr = dirz.mbdr, .mbtr = dirz.mbtr, .data = dirz.data, .nich = s.nich, .maxb = @as(usize, conf.file_maxz_mebi) * CF.mebi, .live = live };
for (s.prods.items) |prod| { if (std.mem.eql(u8, prod.stat, "mrgd")) continue; const list = (want.getPtr(prod.priv) orelse continue).items; std.mem.sort(sr.Medi, list, {}, older); var done: u32 = cntz.get(prod.priv) orelse 0;
for (list) |one| { if (done >= nich.medi_prod_maxz) break; const key = try std.fmt.allocPrint(aa, "{s}/{s}", .{ prod.priv, one.hash }); if (have.contains(key)) continue; const outc = try mc.copyOne(ctx, one.file, one.hash); switch (outc.kind) { .copied, .have => { try s.out.mediAdd(prod.priv, one.hash, outc.file, if (outc.byte > 0) outc.byte else one.byte, one.bund, one.time, s.nowz); try have.put(aa, key, {}); done += 1; if (outc.kind == .copied) { s.repo.medi_copy += 1; s.repo.byte += outc.byte; } else s.repo.medi_have += 1; }, .miss => s.repo.medi_miss += 1, .bad => s.repo.medi_bad += 1 } } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
