// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Score two listings 0-100 and label the pair: dupl (score >= scor_higz), same (>= scor_lowz), uniq; every point and veto named in whyz
// Flo: pb repost link = 100 > vetoes (year, plate, VIN clash; brand or model clash with no photo match) > plate/VIN + photo (sha256, else dHash) + model + text Jaccard + km + price + seller > cap 100 > label
// I/O: Nich + 2 Items (caller) > Scor (whyz allocator owned); pure
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const kn = @import("ru-keyz-norm.zig"); const dh = @import("im-dhas-make.zig");
// sell = acct + seller id; shaz = sha256 of mb-medi-bund files (sorted); dhas = photo dHashes, flat ones left out
pub const Item = struct { iden: []const u8, sell: []const u8, frst: i64, repo: []const u8 = "", keyz: kn.Keyz, shaz: []const []const u8 = &.{}, dhas: []const u64 = &.{} };
pub const Scor = struct { scor: u32, labl: []const u8, whyz: []const u8 };
fn shazHit(one: []const []const u8, two: []const []const u8) bool { var ia: usize = 0; var ib: usize = 0; while (ia < one.len and ib < two.len) { const ordr = std.mem.order(u8, one[ia], two[ib]); if (ordr == .eq) return true; if (ordr == .lt) ia += 1 else ib += 1; } return false; }
// the closest pair of photo hashes, 64 when either side has none
pub fn dhasNear(one: []const u64, two: []const u64) u32 { var best: u32 = 64; for (one) |ha| { for (two) |hb| best = @min(best, dh.hamm(ha, hb)); } return best; }
fn near(one: i64, two: i64, pcnt: u32) bool { if (one <= 0 or two <= 0) return false; const diff: i64 = @intCast(@abs(one - two)); return diff * 100 <= @as(i64, pcnt) * @max(one, two); }
fn labl(nich: cfgz.Nich, scor: u32) []const u8 { if (scor >= nich.scor_higz) return "dupl"; if (scor >= nich.scor_lowz) return "same"; return "uniq"; }
fn have(text: []const u8) bool { return text.len > 0; }
pub fn scorOf(allo: std.mem.Allocator, nich: cfgz.Nich, one: *const Item, two: *const Item) !Scor { const ka = one.keyz; const kb = two.keyz;
if ((have(one.repo) and std.mem.eql(u8, one.repo, two.iden)) or (have(two.repo) and std.mem.eql(u8, two.repo, one.iden)) or (have(one.repo) and std.mem.eql(u8, one.repo, two.repo))) return .{ .scor = 100, .labl = "dupl", .whyz = "repo" };
if (ka.year > 0 and kb.year > 0 and ka.year != kb.year) return .{ .scor = 0, .labl = "uniq", .whyz = "veto-year" }; if (have(ka.plat) and have(kb.plat) and !std.mem.eql(u8, ka.plat, kb.plat)) return .{ .scor = 0, .labl = "uniq", .whyz = "veto-plat" }; if (have(ka.vinz) and have(kb.vinz) and !std.mem.eql(u8, ka.vinz, kb.vinz)) return .{ .scor = 0, .labl = "uniq", .whyz = "veto-vinz" };
const shaz = shazHit(one.shaz, two.shaz); const dhas = !shaz and dhasNear(one.dhas, two.dhas) <= nich.dhas_maxz; const phot = shaz or dhas; if (!phot and have(ka.bran) and have(kb.bran)) { if (!std.mem.eql(u8, ka.bran, kb.bran)) return .{ .scor = 0, .labl = "uniq", .whyz = "veto-bran" }; if (have(ka.modl) and have(kb.modl) and !std.mem.eql(u8, ka.modl, kb.modl)) return .{ .scor = 0, .labl = "uniq", .whyz = "veto-modl" }; } if (!phot and have(ka.engn) and have(kb.engn) and !std.mem.eql(u8, ka.engn, kb.engn)) return .{ .scor = 0, .labl = "uniq", .whyz = "veto-engn" };
var scor: u32 = 0; var whyz: std.ArrayList(u8) = .empty; const W = struct { fn add(al: std.mem.Allocator, list: *std.ArrayList(u8), sc: *u32, pnts: u32, word: []const u8) !void { if (pnts == 0) return; sc.* += pnts; if (list.items.len > 0) try list.append(al, ','); try list.appendSlice(al, word); } };
if (have(ka.plat) and std.mem.eql(u8, ka.plat, kb.plat)) try W.add(allo, &whyz, &scor, nich.wegt_plat, "plat"); if (have(ka.vinz) and std.mem.eql(u8, ka.vinz, kb.vinz)) try W.add(allo, &whyz, &scor, nich.wegt_plat, "vinz"); if (shaz) try W.add(allo, &whyz, &scor, nich.wegt_shaz, "shaz"); if (dhas) try W.add(allo, &whyz, &scor, nich.wegt_dhas, "dhas");
if (have(ka.modl) and std.mem.eql(u8, ka.bran, kb.bran) and std.mem.eql(u8, ka.modl, kb.modl)) try W.add(allo, &whyz, &scor, nich.wegt_modl, "modl"); const jacc = kn.jaccPcnt(ka.grms, kb.grms); try W.add(allo, &whyz, &scor, nich.wegt_text * jacc / 100, try std.fmt.allocPrint(allo, "text{d}", .{jacc}));
if (near(ka.kmzz, kb.kmzz, nich.kmzz_pcnt)) try W.add(allo, &whyz, &scor, nich.wegt_kmzz, "kmzz"); if (near(ka.pric, kb.pric, nich.pric_pcnt)) try W.add(allo, &whyz, &scor, nich.wegt_pric, "pric"); if (std.mem.eql(u8, one.sell, two.sell)) try W.add(allo, &whyz, &scor, nich.wegt_sell, "sell");
scor = @min(scor, 100); return .{ .scor = scor, .labl = labl(nich, scor), .whyz = whyz.items }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
