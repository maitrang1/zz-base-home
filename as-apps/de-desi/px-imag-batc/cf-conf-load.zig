// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data root + partner folder, niches, channel presets (name:longest side:JPEG quality), photos per live run, local time, list size
// Flo: aa-conf-main.json (missing = defaults) > parse (unknown keys refused) > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .partmax = 100, .pathmax = 300, .nichmax = 20 };
pub const NICH = [_][]const u8{"cars"}; pub const PRES = [_][]const u8{ "fbmp:2048:88", "zalo:1600:85", "site:1920:82" };
// pres_list = "<4 lowercase letters>:<longest side px 320-8192>:<JPEG quality 40-100>"; run_maxz = JPEG files made per live run
pub const Conf = struct { data_loca_wind: []const u8 = "E:\\.zz-base-part", data_loca_unix: []const u8 = "~/.zz-base-part", part_iden: []const u8 = "", part_fold: []const u8 = "", nich_list: []const []const u8 = &NICH, pres_list: []const []const u8 = &PRES, run_maxz: u32 = 40, utcz_mins: i32 = 420, list_maxz: u32 = 50 };
pub const Pres = struct { name: []const u8, side: u32, qual: u32 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON, has an unknown key or a wrong value type", "aa-conf-main.json"); try confChek(conf); return conf; }
pub fn partOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.partmax) return false; for (text) |chr| { if (!std.ascii.isAlphanumeric(chr) and chr != '_' and chr != '-') return false; } return true; }
pub fn foldOk(text: []const u8) bool { if (text.len != 14 or text[4] != '/' or text[9] != '/') return false; const lead = "abc"; for (0..3) |ix| { const at = ix * 5; if (text[at] != lead[ix]) return false; for (text[at + 1 .. at + 4]) |chr| { if (!std.ascii.isDigit(chr)) return false; } } return true; }
pub fn partReady(conf: Conf) bool { return partOk(conf.part_iden) and foldOk(conf.part_fold); }
pub fn nichOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.nichmax) return false; for (text) |chr| { if (!std.ascii.isLower(chr) and !std.ascii.isDigit(chr)) return false; } return true; }
pub fn nichHas(conf: Conf, nich: []const u8) bool { for (conf.nich_list) |one| { if (std.mem.eql(u8, one, nich)) return true; } return false; }
pub fn presOf(text: []const u8) ?Pres { var iter = std.mem.splitScalar(u8, text, ':'); const name = iter.next() orelse return null; const sidz = iter.next() orelse return null; const qual = iter.next() orelse return null; if (iter.next() != null or name.len != 4) return null; for (name) |chr| { if (!std.ascii.isLower(chr)) return null; } const side = std.fmt.parseInt(u32, sidz, 10) catch return null; const qlty = std.fmt.parseInt(u32, qual, 10) catch return null; if (side < 320 or side > 8192 or qlty < 40 or qlty > 100) return null; return .{ .name = name, .side = side, .qual = qlty }; }
pub fn presFind(conf: Conf, name: []const u8) ?Pres { for (conf.pres_list) |one| { if (presOf(one)) |pp| { if (std.mem.eql(u8, pp.name, name)) return pp; } } return null; }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_loca_wind, conf.data_loca_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("paths must be set, up to 300 characters", "data_loca_*"); } if (conf.part_iden.len > 0 and !partOk(conf.part_iden)) return bad("part_iden has a bad character", "part_iden"); if (conf.part_fold.len > 0 and !foldOk(conf.part_fold)) return bad("part_fold must look like a000/b000/c000", "part_fold");
if (conf.nich_list.len == 0 or conf.nich_list.len > 20) return bad("nich_list: 1-20 niche ids", "nich_list"); for (conf.nich_list) |one| { if (!nichOk(one)) return bad("nich_list: lowercase letters and digits, up to 20", one); }
if (conf.pres_list.len == 0 or conf.pres_list.len > 12) return bad("pres_list: 1-12 presets", "pres_list"); for (conf.pres_list, 0..) |one, ix| { const pp = presOf(one) orelse return bad("pres_list: name:side:quality, e.g. fbmp:2048:88 (side 320-8192, quality 40-100)", one); for (conf.pres_list[0..ix]) |old| { if (std.mem.eql(u8, old[0..4], pp.name)) return bad("pres_list: a preset name repeats", pp.name); } }
if (conf.run_maxz < 1 or conf.run_maxz > 1000) return bad("run_maxz 1-1000", "run_maxz"); if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins"); if (conf.list_maxz < 1 or conf.list_maxz > 1000) return bad("list_maxz 1-1000", "list_maxz"); }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
