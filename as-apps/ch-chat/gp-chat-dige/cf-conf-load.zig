// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data root + partner folder, local time offset, what counts as busy, digest sizes, stop words, the optional AI summary (off by default)
// Flo: aa-conf-main.json (missing = defaults) > unknown-key check (top, ai) > parse > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .partmax = 100, .pathmax = 300, .stopmax = 500 };
const STOP = [_][]const u8{ "và", "là", "có", "của", "cho", "các", "một", "này", "đã", "được", "không", "với", "thì", "mà", "nhé", "ạ", "ơi", "em", "anh", "chị", "ko", "k", "đi", "ra", "vào", "lên", "nha", "nhá", "thế", "vậy", "rồi", "cũng", "như", "để", "trong", "ở", "từ", "hay", "còn", "lại", "rất", "nữa", "the", "and" };
// the AI summary: one call per busy group per day, prompt on stdin, answer = one JSON object
pub const Aiaz = struct { enab: bool = false, exec: []const u8 = "claude", argz: []const []const u8 = &.{"-p"}, time_secs: u32 = 180, line_maxz: u32 = 300 };
pub const Conf = struct { data_loca_wind: []const u8 = "E:\\.zz-base-part", data_loca_unix: []const u8 = "~/.zz-base-part", part_iden: []const u8 = "", part_fold: []const u8 = "", utcz_mins: i32 = 420, busy_minz: u32 = 20, grpz_only: bool = true, word_maxz: u32 = 10, ques_maxz: u32 = 5, stop_list: []const []const u8 = &STOP, ai_call: Aiaz = .{}, list_maxz: u32 = 30 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch |err3| { if (err3 == error.UnknownField) return bad("unknown config key", "aa-conf-main.json"); return bad("config is not valid JSON or has a wrong value type", "aa-conf-main.json"); }; try confChek(conf); return conf; }
fn rngz(valu: u32, lowz: u32, higz: u32) bool { return valu >= lowz and valu <= higz; }
pub fn partOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.partmax) return false; for (text) |chr| { if (!std.ascii.isAlphanumeric(chr) and chr != '_' and chr != '-') return false; } return true; }
pub fn foldOk(text: []const u8) bool { if (text.len != 14 or text[4] != '/' or text[9] != '/') return false; const lead = "abc"; for (0..3) |ix| { const at = ix * 5; if (text[at] != lead[ix]) return false; for (text[at + 1 .. at + 4]) |chr| { if (!std.ascii.isDigit(chr)) return false; } } return true; }
pub fn partReady(conf: Conf) bool { return partOk(conf.part_iden) and foldOk(conf.part_fold); }
pub fn confChek(conf: Conf) !void { if (conf.data_loca_wind.len == 0 or conf.data_loca_unix.len == 0) return bad("data_loca_wind and data_loca_unix must be set", "data_loca_*"); if (conf.part_iden.len > 0 and !partOk(conf.part_iden)) return bad("part_iden has a bad character", "part_iden"); if (conf.part_fold.len > 0 and !foldOk(conf.part_fold)) return bad("part_fold must look like a000/b000/c000", "part_fold"); if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins");
if (!rngz(conf.busy_minz, 1, 100_000) or !rngz(conf.word_maxz, 0, 50) or !rngz(conf.ques_maxz, 0, 50) or !rngz(conf.list_maxz, 1, 1000)) return bad("busy_minz 1-100000, word_maxz 0-50, ques_maxz 0-50, list_maxz 1-1000", "busy_minz / word_maxz / ques_maxz / list_maxz"); if (conf.stop_list.len > CF.stopmax) return bad("stop_list holds at most 500 words", "stop_list");
const ai = conf.ai_call; if (ai.exec.len == 0 or ai.exec.len > CF.pathmax or ai.argz.len > 20 or !rngz(ai.time_secs, 5, 3600) or !rngz(ai.line_maxz, 10, 5000)) return bad("ai_call: exec set (up to 300), argz up to 20, time_secs 5-3600, line_maxz 10-5000", "ai_call"); }
pub fn dataRoot(conf: Conf, windows: bool) []const u8 { return if (windows) conf.data_loca_wind else conf.data_loca_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
