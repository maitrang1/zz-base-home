// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Score one creator for one brief: niche, region, engagement, gates
// Flo: fold brief words once (prep) > per creator: tier, engagement bps, niche hits, region best source, total > first failing gate
// I/O: Prep + Conf + Cand (caller) > Sres (why text from the row allocator); integers only, same input same score
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const brie2 = @import("ru-brie-pars.zig"); const fold = @import("ut-text-fold.zig"); const type3 = @import("st-find-type.zig");
const CF = .{ .erxx = 1000000000, .cent = 100, .bpsz = 10000 };
pub const Prep = struct { brie: brie2.Brie, nich: []const []const u8, excl: []const []const u8, regi: []const []const u8 };
fn foldAll(allo: std.mem.Allocator, list: []const []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; for (list) |item| try outp.append(allo, try fold.fold(allo, item)); return outp.items; }
pub fn prepMake(allo: std.mem.Allocator, brie: brie2.Brie) !Prep { return .{ .brie = brie, .nich = try foldAll(allo, brie.nich_list), .excl = try foldAll(allo, brie.nich_excl), .regi = try foldAll(allo, brie.regi_list) }; }
pub fn tierOf(conf: cfgz.Conf, foll: i64) []const u8 { if (foll < 0) return "unkn"; var outp = conf.tier_list[0].tier; for (conf.tier_list) |tier| { if (tier.foll_from <= foll) outp = tier.tier; } return outp; }
pub fn erOf(cnd: type3.Cand) i64 { if (cnd.foll <= 0) return -1; var sumz: i64 = 0; var known = false; const vals = [_]i64{ cnd.like_aver, cnd.comm_aver, cnd.shar_aver, cnd.save_aver }; for (vals) |valu| { if (valu >= 0) { sumz += valu; known = true; } } if (!known) return -1; return @divTrunc(sumz * CF.bpsz, cnd.foll); }
pub fn benchOf(conf: cfgz.Conf, plat: []const u8, tier: []const u8) i64 { for (conf.bnch_list) |row| { if (std.mem.eql(u8, row.plat, plat) and std.mem.eql(u8, row.tier, tier)) return row.medi_bpsz; } return conf.bnch_dflt_bpsz; }
pub fn engaOf(erat: i64, bnch: i64) i64 { if (erat < 0) return 0; const erc = @min(erat, CF.erxx); return @min(CF.cent, @divTrunc(erc * CF.cent, 2 * bnch)); }
fn inList(list: []const []const u8, item: []const u8) bool { for (list) |each| { if (std.mem.eql(u8, each, item)) return true; } return false; }
fn hitCnt(hayz: []const u8, list: []const []const u8) i64 { var cntz: i64 = 0; for (list) |kwzz| { if (fold.hasWord(hayz, kwzz)) cntz += 1; } return cntz; }
const Regi = struct { scor: i64, srcz: []const u8 };
fn regiOf(allo: std.mem.Allocator, conf: cfgz.Conf, prep: Prep, cnd: type3.Cand) !Regi { if (prep.regi.len == 0 and prep.brie.lang_list.len == 0) return .{ .scor = CF.cent, .srcz = "any" }; var best: Regi = .{ .scor = 0, .srcz = "none" }; const locz = try fold.fold(allo, cnd.loca); if (hitCnt(locz, prep.regi) > 0) best = .{ .scor = CF.cent, .srcz = "loca" }; if (cnd.audi_regi_perc >= 0 and cnd.audi_regi_perc > best.scor) best = .{ .scor = cnd.audi_regi_perc, .srcz = "audi" }; if (cnd.lang.len > 0 and inList(prep.brie.lang_list, cnd.lang) and conf.regi_lang_scor > best.scor) best = .{ .scor = conf.regi_lang_scor, .srcz = "lang" }; return best; }
fn gateOf(conf: cfgz.Conf, prep: Prep, cnd: type3.Cand, exch: bool, erat: i64) []const u8 { const brie = prep.brie; if (brie.plat_list.len > 0 and !inList(brie.plat_list, cnd.plat)) return "plat"; if (cnd.foll < 0) return "foll_unkn"; if (cnd.foll < brie.foll_minz) return "foll_lowz"; if (brie.foll_maxz > 0 and cnd.foll > brie.foll_maxz) return "foll_high"; if (cnd.post_samp >= 0 and cnd.post_samp < conf.samp_minz) return "samp_fewz"; if (exch) return "excl"; if (brie.need_enga and erat < 0) return "enga_need"; return ""; }
pub fn scoreOne(allo: std.mem.Allocator, conf: cfgz.Conf, prep: Prep, cnd: type3.Cand) !type3.Sres { const brie = prep.brie; const tier = tierOf(conf, cnd.foll); const erat = erOf(cnd); const bnch = benchOf(conf, cnd.plat, tier);
const joyn = try std.mem.join(allo, " ", &.{ cnd.name, cnd.bioz, cnd.tags }); const hayz = try fold.fold(allo, joyn); const hits = hitCnt(hayz, prep.nich); const denz: i64 = @max(1, @min(conf.nich_hits_full, @as(i64, @intCast(prep.nich.len)))); const nich = @min(CF.cent, @divTrunc(hits * CF.cent, denz)); const exch = hitCnt(hayz, prep.excl) > 0;
const regi = try regiOf(allo, conf, prep, cnd); const enga = engaOf(erat, bnch); const tota = @divTrunc(nich * brie.weig_nich + regi.scor * brie.weig_regi + enga * brie.weig_enga, CF.cent);
const whyz = if (erat >= 0) try std.fmt.allocPrint(allo, "n={d}/{d} r={s} e={d}/{d} t={s}", .{ hits, denz, regi.srcz, erat, bnch, tier }) else try std.fmt.allocPrint(allo, "n={d}/{d} r={s} e=?/{d} t={s}", .{ hits, denz, regi.srcz, bnch, tier });
return .{ .tier = tier, .nich = nich, .regi = regi.scor, .enga = enga, .tota = tota, .erat = erat, .gate = gateOf(conf, prep, cnd, exch, erat), .whyz = whyz }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
