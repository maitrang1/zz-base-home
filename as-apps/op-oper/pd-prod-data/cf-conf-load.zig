// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data root + partner folder, niches, the source databases, which statuses count as for sale
// Flo: aa-conf-main.json (missing = defaults) > parse (unknown keys refused) > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
// SQLite attaches at most 10 databases
const CF = .{ .maxz = 65536, .partmax = 100, .pathmax = 300, .nichmax = 20, .sorcmax = 10, .namemax = 8, .statmax = 8 };
pub const NICH_DEF = "cars";
pub const Base = enum { part, data };
// name = the table prefix in the joined DB; base = partner folder or data root; {nich} in path = the niche
pub const Sorc = struct { name: []const u8, base: Base = .part, path: []const u8 };
pub const SORC_DEF = [_]Sorc{ .{ .name = "pm", .path = "op-oper/pm-prod-mast/data/pm-prod-mast-{nich}.db" }, .{ .name = "mb", .path = "op-oper/mb-medi-bund/data/mb-medi-bund-{nich}.db" }, .{ .name = "rank", .path = "mk-mark/pr-prod-rank/data/pr-prod-rank-{nich}.db" }, .{ .name = "desc", .path = "dc-docs/pd-prod-desc/data/pd-prod-desc-{nich}.db" } };
pub const Conf = struct { data_loca_wind: []const u8 = "E:\\.zz-base-part", data_loca_unix: []const u8 = "~/.zz-base-part", part_iden: []const u8 = "", part_fold: []const u8 = "", nich_list: []const []const u8 = &.{NICH_DEF}, sorc_list: []const Sorc = &SORC_DEF, sale_stat: []const []const u8 = &.{ "draf", "redy", "live" }, list_maxz: u32 = 50, phot_mini: u32 = 2 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON, has an unknown key or a wrong value type", "aa-conf-main.json"); try confChek(conf); return conf; }
pub fn partOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.partmax) return false; for (text) |chr| { if (!std.ascii.isAlphanumeric(chr) and chr != '_' and chr != '-') return false; } return true; }
pub fn foldOk(text: []const u8) bool { if (text.len != 14 or text[4] != '/' or text[9] != '/') return false; const lead = "abc"; for (0..3) |ix| { const at = ix * 5; if (text[at] != lead[ix]) return false; for (text[at + 1 .. at + 4]) |chr| { if (!std.ascii.isDigit(chr)) return false; } } return true; }
pub fn partReady(conf: Conf) bool { return partOk(conf.part_iden) and foldOk(conf.part_fold); }
// --pool: run on another partner's data, every other setting unchanged
pub fn poolSet(conf: *Conf, pool: []const u8) !void { const at = std.mem.findScalar(u8, pool, ':') orelse 0; if (at == 0 or !partOk(pool[0..at]) or !foldOk(pool[at + 1 ..])) return bad("--pool needs pa_...:aNNN/bNNN/cNNN", pool); conf.part_iden = pool[0..at]; conf.part_fold = pool[at + 1 ..]; }
fn wordOk(text: []const u8, most: usize) bool { if (text.len == 0 or text.len > most) return false; for (text) |chr| { if (!std.ascii.isLower(chr)) return false; } return true; }
pub fn nichHas(conf: Conf, nich: []const u8) bool { for (conf.nich_list) |one| { if (std.mem.eql(u8, one, nich)) return true; } return false; }
// relative, forward slashes, no "..": a source cannot point outside its base folder
fn pathOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.pathmax or text[0] == '/' or std.mem.indexOfScalar(u8, text, '\\') != null or std.mem.indexOfScalar(u8, text, ':') != null) return false; var iter = std.mem.splitScalar(u8, text, '/'); while (iter.next()) |part| { if (part.len == 0 or std.mem.eql(u8, part, "..")) return false; } return true; }
fn sorcChek(list: []const Sorc) !void { if (list.len == 0 or list.len > CF.sorcmax) return bad("sorc_list: 1 to 10 sources", "sorc_list"); var pmzz = false; for (list, 0..) |one, indx| { if (!wordOk(one.name, CF.namemax) or std.mem.eql(u8, one.name, "main") or std.mem.eql(u8, one.name, "temp") or std.mem.eql(u8, one.name, "prod")) return bad("sorc_list name: up to 8 lowercase letters, not main, temp or prod", one.name); for (list[0..indx]) |old| { if (std.mem.eql(u8, old.name, one.name)) return bad("sorc_list name used twice", one.name); } if (!pathOk(one.path)) return bad("sorc_list path: relative, forward slashes, no '..'", one.name); if (std.mem.eql(u8, one.name, "pm")) pmzz = true; } if (!pmzz) return bad("sorc_list needs the pm source (the car list)", "pm"); }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_loca_wind, conf.data_loca_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("paths must be set, up to 300 characters", "data_loca_*"); } if (conf.part_iden.len > 0 and !partOk(conf.part_iden)) return bad("part_iden has a bad character", "part_iden"); if (conf.part_fold.len > 0 and !foldOk(conf.part_fold)) return bad("part_fold must look like a000/b000/c000", "part_fold");
if (conf.nich_list.len == 0 or conf.nich_list.len > CF.nichmax) return bad("nich_list: 1 to 20 niches", "nich_list"); for (conf.nich_list) |one| { if (!wordOk(one, CF.nichmax)) return bad("nich_list: lowercase letters, up to 20", one); } try sorcChek(conf.sorc_list); if (conf.sale_stat.len == 0 or conf.sale_stat.len > CF.statmax) return bad("sale_stat: 1 to 8 statuses", "sale_stat"); for (conf.sale_stat) |one| { if (!wordOk(one, CF.namemax)) return bad("sale_stat: lowercase words such as draf, redy, live", one); } if (conf.list_maxz < 1 or conf.list_maxz > 1000) return bad("list_maxz 1-1000", "list_maxz"); if (conf.phot_mini < 1 or conf.phot_mini > 20) return bad("phot_mini 1-20", "phot_mini"); }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
