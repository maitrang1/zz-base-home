// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json; unknown keys are refused
// Flo: read file > strict JSON parse > range and shape checks > Conf
// I/O: config path (caller) > Conf, or BadConfig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin");
const CF = .{ .maxz = 262144 };
pub const Part = struct { part_iden: []const u8 = "", part_fold: []const u8 = "", zalo_acct: []const u8 = "main", self_chat: []const u8 = "Cloud của tôi", zaoa_auth: []const u8 = "" };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-part", data_dirz_unix: []const u8 = "~/.zz-base-part", part_list: []const Part = &.{}, zalo_exec: []const u8 = "za-zalo-webs", zalo_data_wind: []const u8 = "E:\\.zz-base-part\\as-apps\\ch-chat\\za-zalo-webs", zalo_data_unix: []const u8 = "~/.zz-base-part/as-apps/ch-chat/za-zalo-webs", send_argz: []const []const u8 = &.{ "run", "send", "{name}", "{text}", "--acct", "{acct}", "--live", "--json" }, file_argz: []const []const u8 = &.{ "run", "file", "{name}", "{file}", "--acct", "{acct}", "--live", "--json" }, agai_argz: []const []const u8 = &.{"--again"}, chek_exec: []const u8 = "lw-clai-chec", chek_argz: []const []const u8 = &.{ "chek", "--text", "{text}" }, tzon_mins: i32 = 420, hour_open: u8 = 8, hour_shut: u8 = 21, post_cap_dayz: u32 = 10, grou_cap_dayz: u32 = 2, post_gapz_mins: u32 = 120, grou_wait_secs: u32 = 90, grou_jitr_secs: u32 = 60, run_grou_maxz: u32 = 5, fail_strk_maxz: u32 = 2, runz_secs_maxz: u32 = 600, text_byte_maxz: u32 = 3000, medi_maxz: u32 = 10, medi_byte_maxz: u64 = 104857600, medi_exts: []const []const u8 = &.{ "jpg", "jpeg", "png", "gif", "webp", "mp4", "mov" }, busy_msec: u32 = 5000, secr_dirz: []const u8 = "~/.zz-base-secr/as-apps/ch-chat/za-zalo-post", zaoa_tokn_urlz: []const u8 = "https://oauth.zaloapp.com/v4/oa/access_token", zaoa_crea_urlz: []const u8 = "https://openapi.zalo.me/v2.0/article/create", zaoa_veri_urlz: []const u8 = "https://openapi.zalo.me/v2.0/article/verify", zaoa_stat: []const u8 = "show", zaoa_tmoz_secs: u32 = 30, zaoa_wait_secs: u32 = 3 };
pub fn dataDirz(conf: Conf) []const u8 { return if (builtin.os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
pub fn zaloData(conf: Conf) []const u8 { return if (builtin.os.tag == .windows) conf.zalo_data_wind else conf.zalo_data_unix; }
pub fn idenOk(text: []const u8) bool { if (text.len < 4 or text.len > 64 or !std.mem.startsWith(u8, text, "pa_")) return false; for (text[3..]) |chr| { if (!std.ascii.isLower(chr) and !std.ascii.isDigit(chr)) return false; } return true; }
// a000/b000/c000: three parts, one letter a-c then three digits
pub fn foldOk(text: []const u8) bool { if (text.len != 14) return false; for (text, 0..) |chr, indx| { const want: enum { let, dig, sep } = switch (indx % 5) { 0 => .let, 4 => .sep, else => .dig }; const good = switch (want) { .let => chr == "abc"[indx / 5], .dig => std.ascii.isDigit(chr), .sep => chr == '/' }; if (!good) return false; } return true; }
pub fn acctOk(text: []const u8) bool { if (text.len == 0 or text.len > 16) return false; for (text) |chr| { if (!std.ascii.isLower(chr) and !std.ascii.isDigit(chr) and chr != '-') return false; } return true; }
pub fn partOf(conf: Conf, iden: []const u8) ?Part { for (conf.part_list) |part| { if (std.mem.eql(u8, part.part_iden, iden)) return part; } return null; }
// tokens only travel over TLS; plain http is for a local test server
fn urlOk(url: []const u8) bool { return std.mem.startsWith(u8, url, "https://") or std.mem.startsWith(u8, url, "http://127.0.0.1:"); }
fn hasWord(argz: []const []const u8, word: []const u8) bool { for (argz) |item| { if (std.mem.eql(u8, item, word)) return true; } return false; }
pub fn confChek(conf: Conf) !void {
for (conf.part_list) |part| { if (!idenOk(part.part_iden) or !foldOk(part.part_fold) or !acctOk(part.zalo_acct) or part.self_chat.len == 0 or part.self_chat[0] == '-') return error.BadConfig; }
if (!urlOk(conf.zaoa_tokn_urlz) or !urlOk(conf.zaoa_crea_urlz) or !urlOk(conf.zaoa_veri_urlz) or conf.zaoa_tmoz_secs == 0 or conf.zaoa_wait_secs > 60 or (!std.mem.eql(u8, conf.zaoa_stat, "show") and !std.mem.eql(u8, conf.zaoa_stat, "hide"))) return error.BadConfig;
if (conf.zalo_exec.len == 0 or !hasWord(conf.send_argz, "{name}") or !hasWord(conf.send_argz, "{text}") or !hasWord(conf.file_argz, "{name}") or !hasWord(conf.file_argz, "{file}")) return error.BadConfig;
if (conf.chek_exec.len > 0 and !hasWord(conf.chek_argz, "{text}")) return error.BadConfig;
if (conf.hour_open >= conf.hour_shut or conf.hour_shut > 24 or conf.tzon_mins < -840 or conf.tzon_mins > 840) return error.BadConfig;
if (conf.post_cap_dayz == 0 or conf.grou_cap_dayz == 0 or conf.run_grou_maxz == 0 or conf.fail_strk_maxz == 0 or conf.runz_secs_maxz == 0 or conf.grou_wait_secs > 3600 or conf.grou_jitr_secs > 3600) return error.BadConfig;
if (conf.text_byte_maxz == 0 or conf.text_byte_maxz > 4000 or conf.medi_maxz == 0 or conf.medi_byte_maxz == 0 or conf.medi_exts.len == 0) return error.BadConfig; }
pub fn confParse(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .allocate = .alloc_always }) catch return error.BadConfig; try confChek(conf); return conf; }
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch return error.BadConfig; return confParse(allo, byte); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
