// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data root, partners, tool exe, pacing, limits
// Flo: aa-conf-main.json (missing = defaults) > parse (unknown keys refused) > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .partmax = 100, .pathmax = 300 };
pub const Part = struct { iden: []const u8, fold: []const u8, acct: []const u8 = "", page_url: []const u8 = "", loca: []const u8 = "", regi: []const u8 = "" };
pub const Conf = struct { data_loca_wind: []const u8 = "E:\\.zz-base-part", data_loca_unix: []const u8 = "~/.zz-base-part", part_list: []const Part = &.{}, fbzz_exez_wind: []const u8 = "E:\\zz-base-home\\as-apps\\ch-chat\\fb-face-webs\\zig-out\\bin\\fb-face-webs.exe", fbzz_exez_unix: []const u8 = "fb-face-webs", tool_secs: u32 = 900, run_maxz: u32 = 3, gap_secs_minz: u32 = 60, gap_secs_maxz: u32 = 180, rest_mins: u32 = 60, tick_maxz: u32 = 10, media_maxz: u32 = 10, media_mbyt_maxz: u32 = 100, text_maxz: u32 = 8000, utcz_mins: i32 = 420, list_maxz: u32 = 50 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON, has an unknown key or a wrong value type", "aa-conf-main.json"); try confChek(conf); return conf; }
pub fn partOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.partmax) return false; for (text) |chr| { if (!std.ascii.isAlphanumeric(chr) and chr != '_' and chr != '-') return false; } return true; }
pub fn foldOk(text: []const u8) bool { if (text.len != 14 or text[4] != '/' or text[9] != '/') return false; const lead = "abc"; for (0..3) |ix| { const at = ix * 5; if (text[at] != lead[ix]) return false; for (text[at + 1 .. at + 4]) |chr| { if (!std.ascii.isDigit(chr)) return false; } } return true; }
pub fn partFind(conf: Conf, iden: []const u8) ?Part { for (conf.part_list) |one| { if (std.mem.eql(u8, one.iden, iden)) return one; } return null; }
fn within(valu: u32, low: u32, high: u32, keyz: []const u8) !void { if (valu < low or valu > high) return bad("number out of range (see CONFIG.md)", keyz); }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_loca_wind, conf.data_loca_unix, conf.fbzz_exez_wind, conf.fbzz_exez_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("paths must be set, up to 300 characters", "data_loca_* / fbzz_exez_*"); }
for (conf.part_list, 0..) |one, ix| { if (!partOk(one.iden)) return bad("iden: letters, digits, _ and -", "part_list.iden"); if (!foldOk(one.fold)) return bad("fold must look like a000/b000/c000", "part_list.fold"); if (one.acct.len > 0 and (!partOk(one.acct) or std.mem.eql(u8, one.acct, "all"))) return bad("acct: one account id from user-acct.json, never all", "part_list.acct"); for (conf.part_list[0..ix]) |two| { if (std.mem.eql(u8, one.iden, two.iden)) return bad("same partner twice", one.iden); } }
try within(conf.tool_secs, 10, 3600, "tool_secs"); try within(conf.run_maxz, 1, 20, "run_maxz"); try within(conf.gap_secs_minz, 0, 3600, "gap_secs_minz"); try within(conf.gap_secs_maxz, conf.gap_secs_minz, 3600, "gap_secs_maxz"); try within(conf.rest_mins, 0, 1440, "rest_mins"); try within(conf.tick_maxz, 1, 20, "tick_maxz"); try within(conf.media_maxz, 1, 30, "media_maxz"); try within(conf.media_mbyt_maxz, 1, 1024, "media_mbyt_maxz"); try within(conf.text_maxz, 1, 20000, "text_maxz"); try within(conf.list_maxz, 1, 1000, "list_maxz"); if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840", "utcz_mins"); }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
