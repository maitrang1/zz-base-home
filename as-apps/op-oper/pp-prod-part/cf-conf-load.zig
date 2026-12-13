// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data root, partner folder, product pool, local time, list size; per niche: the category rules (a partner file holds only those)
// Flo: aa-conf-main.json (missing = defaults) > parse (unknown keys refused) > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .partmax = 100, .pathmax = 300, .nichmax = 20, .catemax = 50, .bandmax = 30, .spec = "spec:" };
// the niche used when nich_list is empty
pub const NICH_DEF = "cars";
pub const FROMZ = [_][]const u8{ "group", "seller", "bran", "modl", "year", "stat", "trim", "engn", "price" };
// from = a field of FROMZ or "spec:<sheet field>"; band_list = ascending range edges (price and year only), in units of `unit`
// only_list (group, bran) = a list of values, or {value: note}; for group the value is the Zalo group id; empty = everything. drop = also leave out products with no listed value
pub const Only = struct { map: std.StringArrayHashMapUnmanaged([]const u8) = .empty,
pub fn jsonParse(allo: std.mem.Allocator, sors: anytype, opts: std.json.ParseOptions) !Only { if (try sors.peekNextTokenType() != .array_begin) return .{ .map = (try std.json.innerParse(std.json.ArrayHashMap([]const u8), allo, sors, opts)).map }; var outp: Only = .{}; for (try std.json.innerParse([]const []const u8, allo, sors, opts)) |one| try outp.map.put(allo, one, one); return outp; }
// values match without case
pub fn has(self: Only, valu: []const u8) bool { for (self.map.keys()) |one| { if (std.ascii.eqlIgnoreCase(one, valu)) return true; } return false; } };
pub const Cate = struct { from: []const u8, band_list: []const i64 = &.{}, unit: i64 = 1, only_list: Only = .{}, drop: bool = false };
pub const Cates = std.json.ArrayHashMap(Cate);
pub const Nich = struct { cate_list: Cates = .{} };
pub const List = std.json.ArrayHashMap(Nich);
pub const Conf = struct { data_loca_wind: []const u8 = "E:\\.zz-base-part", data_loca_unix: []const u8 = "~/.zz-base-part", part_iden: []const u8 = "", part_fold: []const u8 = "", pool_iden: []const u8 = "", pool_fold: []const u8 = "", nich_list: List = .{}, utcz_mins: i32 = 420, list_maxz: u32 = 50 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON, has an unknown key or a wrong value type", "aa-conf-main.json"); try confChek(conf); return poolFill(conf); }
// no pool named = the config's own partner; filled here, before --part can change the partner
fn poolFill(conf: Conf) Conf { var outp = conf; if (outp.pool_iden.len == 0) { outp.pool_iden = conf.part_iden; outp.pool_fold = conf.part_fold; } return outp; }
// another partner's own file: its categories and nothing else, so it cannot move the data root or the pool
pub const Part = struct { nich_list: List = .{} };
pub fn partConf(allo: std.mem.Allocator, iozz: std.Io, conf: Conf, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 != error.FileNotFound) return err3; logz.logz("conf", .erro, "partner settings file not found", path, "add it (see HOW-TO)"); return error.NoPartConf; }; const part = std.json.parseFromSliceLeaky(Part, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("a partner file holds valid JSON with nich_list only", path); if (part.nich_list.map.count() == 0) return bad("a partner file needs nich_list", path); var outp = conf; outp.nich_list = part.nich_list; try confChek(outp); return outp; }
pub fn partOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.partmax) return false; for (text) |chr| { if (!std.ascii.isAlphanumeric(chr) and chr != '_' and chr != '-') return false; } return true; }
pub fn foldOk(text: []const u8) bool { if (text.len != 14 or text[4] != '/' or text[9] != '/') return false; const lead = "abc"; for (0..3) |ix| { const at = ix * 5; if (text[at] != lead[ix]) return false; for (text[at + 1 .. at + 4]) |chr| { if (!std.ascii.isDigit(chr)) return false; } } return true; }
pub fn partReady(conf: Conf) bool { return partOk(conf.part_iden) and foldOk(conf.part_fold); }
// niche ids, category names and sheet field names share one safe shape
pub fn nameOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.nichmax) return false; for (text) |chr| { if (!std.ascii.isLower(chr) and !std.ascii.isDigit(chr) and chr != '_' and chr != '-') return false; } return true; }
// the sheet field of a "spec:<name>" rule, null for every other rule
pub fn specName(from: []const u8) ?[]const u8 { return if (std.mem.startsWith(u8, from, CF.spec)) from[CF.spec.len..] else null; }
// null = not a configured niche
pub fn nichGet(conf: Conf, nich: []const u8) ?Nich { if (conf.nich_list.map.count() == 0) return if (std.mem.eql(u8, nich, NICH_DEF)) .{} else null; return conf.nich_list.map.get(nich); }
pub fn nichIds(allo: std.mem.Allocator, conf: Conf) ![]const []const u8 { if (conf.nich_list.map.count() == 0) return allo.dupe([]const u8, &.{NICH_DEF}); return allo.dupe([]const u8, conf.nich_list.map.keys()); }
fn fromOk(from: []const u8) bool { if (specName(from)) |name| return nameOk(name); for (FROMZ) |one| { if (std.mem.eql(u8, one, from)) return true; } return false; }
fn cateOne(name: []const u8, cate: Cate) !void { if (!nameOk(name)) return bad("cate_list: names are lowercase letters, digits, _ and -, up to 20", name); if (!fromOk(cate.from)) return bad("from must be group, seller, bran, modl, year, stat, trim, engn, price or spec:<field>", name); if (cate.unit < 1) return bad("unit must be 1 or more", name); const grup = std.mem.eql(u8, cate.from, "group"); if (cate.only_list.map.count() > 0 and !grup and !std.mem.eql(u8, cate.from, "bran")) return bad("only_list only works with group or bran", name); if (cate.drop and cate.only_list.map.count() == 0) return bad("drop needs only_list", name); for (cate.only_list.map.keys()) |one| { if (grup and !partOk(one)) return bad("only_list: each group entry is a Zalo group id", name); if (one.len == 0) return bad("only_list: empty entry", name); } if (cate.band_list.len == 0) return; if (cate.band_list.len > CF.bandmax) return bad("band_list: up to 30 numbers", name); if (!std.mem.eql(u8, cate.from, "price") and !std.mem.eql(u8, cate.from, "year")) return bad("band_list only works with price or year", name); var last: i64 = 0; for (cate.band_list) |edge| { if (edge <= last) return bad("band_list numbers must be above 0 and ascending", name); last = edge; } }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_loca_wind, conf.data_loca_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("paths must be set, up to 300 characters", "data_loca_*"); } if (conf.part_iden.len > 0 and !partOk(conf.part_iden)) return bad("part_iden has a bad character", "part_iden"); if (conf.part_fold.len > 0 and !foldOk(conf.part_fold)) return bad("part_fold must look like a000/b000/c000", "part_fold");
if ((conf.pool_iden.len == 0) != (conf.pool_fold.len == 0)) return bad("pool_iden and pool_fold go together", "pool_*"); if (conf.pool_iden.len > 0 and (!partOk(conf.pool_iden) or !foldOk(conf.pool_fold))) return bad("pool_iden or pool_fold is not valid", "pool_*");
if (conf.nich_list.map.count() > CF.nichmax) return bad("nich_list: up to 20 niches", "nich_list"); var iter = conf.nich_list.map.iterator(); while (iter.next()) |item| { if (!nameOk(item.key_ptr.*)) return bad("nich_list: lowercase letters and digits, up to 20", item.key_ptr.*); const cates = item.value_ptr.cate_list.map; if (cates.count() > CF.catemax) return bad("cate_list: up to 50 categories", item.key_ptr.*); var cit = cates.iterator(); while (cit.next()) |one| try cateOne(one.key_ptr.*, one.value_ptr.*); }
if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins"); if (conf.list_maxz < 1 or conf.list_maxz > 1000) return bad("list_maxz 1-1000", "list_maxz"); }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
