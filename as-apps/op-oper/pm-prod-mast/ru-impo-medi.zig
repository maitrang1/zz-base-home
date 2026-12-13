// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: impo photo step: each live product records up to medi_prod_maxz photos (first by time, one per sha256): its Zalo URL, hash and mb-medi-bund file path; no file is read or copied
// Flo: fill the URL of older rows by hash > mb photo rows by bundle > per product: its posts' photos, oldest first, new hashes only, until the cap > safe hash + path? > medi row
// I/O: State + mb rows (caller) > medi rows; never touches a photo file
// ===================================================================
const std = @import("std"); const st = @import("ru-impo-stat.zig"); const sr = @import("st-srcz-read.zig"); const cfgz = @import("cf-conf-load.zig");
fn older(_: void, one: sr.Medi, two: sr.Medi) bool { if (one.time != two.time) return one.time < two.time; return std.mem.order(u8, one.hash, two.hash) == .lt; }
pub fn hashOk(text: []const u8) bool { if (text.len != 64) return false; for (text) |chr| { if (!std.ascii.isDigit(chr) and (chr < 'a' or chr > 'f')) return false; } return true; }
// mb's relative path: '/' parts, no empty, '.' or '..' part, no '\\' or ':' (readers join it under mb's data folder)
pub fn relaOk(text: []const u8) bool { if (text.len == 0 or text[0] == '/' or std.mem.indexOfAny(u8, text, "\\:") != null) return false; var iter = std.mem.splitScalar(u8, text, '/'); while (iter.next()) |part| { if (part.len == 0 or std.mem.eql(u8, part, ".") or std.mem.eql(u8, part, "..")) return false; } return true; }
pub fn mediAll(s: *st.State, rows: []const sr.Medi, nich: cfgz.Nich) !void { const aa = s.allo; var byb: std.StringHashMapUnmanaged(std.ArrayList(sr.Medi)) = .empty; var bare = try s.out.mediBare(aa); for (rows) |one| { if (one.urlz.len > 0 and bare.remove(one.hash)) s.repo.medi_fill += @intCast(try s.out.mediFill(one.hash, one.urlz)); const got = try byb.getOrPut(aa, one.bund); if (!got.found_existing) got.value_ptr.* = .empty; try got.value_ptr.append(aa, one); }
var have = try s.out.mediKeys(aa); var cntz: std.StringHashMapUnmanaged(u32) = .empty; var kit = have.keyIterator(); while (kit.next()) |key| { const priv = key.*[0 .. std.mem.indexOfScalar(u8, key.*, '/') orelse continue]; const got = try cntz.getOrPut(aa, priv); if (!got.found_existing) got.value_ptr.* = 0; got.value_ptr.* += 1; }
var want: std.StringHashMapUnmanaged(std.ArrayList(sr.Medi)) = .empty; for (s.sighs.items) |one| { const list = byb.get(one.iden) orelse continue; const got = try want.getOrPut(aa, one.priv); if (!got.found_existing) got.value_ptr.* = .empty; try got.value_ptr.appendSlice(aa, list.items); }
for (s.prods.items) |prod| { if (std.mem.eql(u8, prod.stat, "mrgd")) continue; const list = (want.getPtr(prod.priv) orelse continue).items; std.mem.sort(sr.Medi, list, {}, older); var done: u32 = cntz.get(prod.priv) orelse 0;
for (list) |one| { if (done >= nich.medi_prod_maxz) break; const key = try std.fmt.allocPrint(aa, "{s}/{s}", .{ prod.priv, one.hash }); if (have.contains(key)) continue; if (!hashOk(one.hash) or !relaOk(one.file)) { s.repo.medi_bad += 1; continue; } try s.out.mediAdd(prod.priv, one.hash, one.file, one.byte, one.bund, one.time, s.nowz, one.urlz); try have.put(aa, key, {}); done += 1; s.repo.medi_add += 1; } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
