// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data root + partner folder, pick slots (local hours), picks per slot and per day, local time, list size; per niche: score points, freshness, price band and drop, photo minimum, re-pick rule, picks per model
// Flo: aa-conf-main.json (missing = defaults) > parse (unknown keys refused) > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .partmax = 100, .pathmax = 300, .nichmax = 20 };
pub const SLOT = [_]u8{ 9, 13, 19 };
// the niche used when nich_list is empty
pub const NICH_DEF = "cars";
// *_maxz = points of one score part; fres_days = days a post stays "fresh"; pric_band = % under market (or % price fall) that earns all points; drop_days = how long a price fall counts; medi_minz = fewest photos to be picked
// drop_pcnt / redo_days / redo_maxz = pick again only after the public price fell this %, this many days after the last pick, at most this many picks in all (1 = never again); same_maxz = picks of one brand + model per slot (0 = no limit)
pub const Nich = struct { pric_maxz: u32 = 40, fres_maxz: u32 = 30, drop_maxz: u32 = 15, phot_maxz: u32 = 15, fres_days: u32 = 30, pric_band: u32 = 20, drop_days: u32 = 30, medi_minz: u32 = 3, drop_pcnt: u32 = 3, redo_days: u32 = 7, redo_maxz: u32 = 3, same_maxz: u32 = 1 };
pub const List = std.json.ArrayHashMap(Nich);
// slot_list = local hours a pick slot opens (ascending)
pub const Conf = struct { data_loca_wind: []const u8 = "E:\\.zz-base-part", data_loca_unix: []const u8 = "~/.zz-base-part", part_iden: []const u8 = "", part_fold: []const u8 = "", nich_list: List = .{}, slot_list: []const u8 = &SLOT, slot_maxz: u32 = 2, day_maxz: u32 = 6, utcz_mins: i32 = 420, list_maxz: u32 = 50 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON, has an unknown key or a wrong value type", "aa-conf-main.json"); try confChek(conf); return conf; }
pub fn partOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.partmax) return false; for (text) |chr| { if (!std.ascii.isAlphanumeric(chr) and chr != '_' and chr != '-') return false; } return true; }
pub fn foldOk(text: []const u8) bool { if (text.len != 14 or text[4] != '/' or text[9] != '/') return false; const lead = "abc"; for (0..3) |ix| { const at = ix * 5; if (text[at] != lead[ix]) return false; for (text[at + 1 .. at + 4]) |chr| { if (!std.ascii.isDigit(chr)) return false; } } return true; }
pub fn partReady(conf: Conf) bool { return partOk(conf.part_iden) and foldOk(conf.part_fold); }
pub fn nichOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.nichmax) return false; for (text) |chr| { if (!std.ascii.isLower(chr) and !std.ascii.isDigit(chr)) return false; } return true; }
// null = not a configured niche
pub fn nichGet(conf: Conf, nich: []const u8) ?Nich { if (conf.nich_list.map.count() == 0) return if (std.mem.eql(u8, nich, NICH_DEF)) .{} else null; return conf.nich_list.map.get(nich); }
pub fn nichHas(conf: Conf, nich: []const u8) bool { return nichGet(conf, nich) != null; }
pub fn nichIds(allo: std.mem.Allocator, conf: Conf) ![]const []const u8 { if (conf.nich_list.map.count() == 0) return allo.dupe([]const u8, &.{NICH_DEF}); return allo.dupe([]const u8, conf.nich_list.map.keys()); }
fn rngz(valu: u32, lowz: u32, high: u32) bool { return valu >= lowz and valu <= high; }
fn nichOne(name: []const u8, nich: Nich) !void { if (!nichOk(name)) return bad("nich_list: lowercase letters and digits, up to 20", name); for ([_]u32{ nich.pric_maxz, nich.fres_maxz, nich.drop_maxz, nich.phot_maxz }) |one| { if (one > 100) return bad("score points (*_maxz) 0-100", name); } if (!rngz(nich.fres_days, 1, 365)) return bad("fres_days 1-365", name); if (!rngz(nich.pric_band, 1, 90)) return bad("pric_band 1-90 (percent)", name); if (!rngz(nich.drop_days, 1, 365)) return bad("drop_days 1-365", name); if (nich.medi_minz > 100) return bad("medi_minz 0-100", name);
if (!rngz(nich.drop_pcnt, 1, 90)) return bad("drop_pcnt 1-90 (percent)", name); if (!rngz(nich.redo_days, 1, 365)) return bad("redo_days 1-365", name); if (!rngz(nich.redo_maxz, 1, 20)) return bad("redo_maxz 1-20 (picks in all)", name); if (nich.same_maxz > 20) return bad("same_maxz 0-20", name); }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_loca_wind, conf.data_loca_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("paths must be set, up to 300 characters", "data_loca_*"); } if (conf.part_iden.len > 0 and !partOk(conf.part_iden)) return bad("part_iden has a bad character", "part_iden"); if (conf.part_fold.len > 0 and !foldOk(conf.part_fold)) return bad("part_fold must look like a000/b000/c000", "part_fold");
if (conf.nich_list.map.count() > CF.nichmax) return bad("nich_list: up to 20 niches", "nich_list"); var iter = conf.nich_list.map.iterator(); while (iter.next()) |item| try nichOne(item.key_ptr.*, item.value_ptr.*); if (conf.slot_list.len == 0 or conf.slot_list.len > 24) return bad("slot_list: 1-24 local hours", "slot_list"); for (conf.slot_list, 0..) |hour, ix| { if (hour > 23) return bad("slot_list: hours 0-23", "slot_list"); if (ix > 0 and hour <= conf.slot_list[ix - 1]) return bad("slot_list: hours ascending, no repeats", "slot_list"); }
if (!rngz(conf.slot_maxz, 1, 20)) return bad("slot_maxz 1-20 (picks per slot)", "slot_maxz"); if (!rngz(conf.day_maxz, 1, 100)) return bad("day_maxz 1-100 (picks per day)", "day_maxz"); if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins"); if (!rngz(conf.list_maxz, 1, 1000)) return bad("list_maxz 1-1000", "list_maxz"); }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
