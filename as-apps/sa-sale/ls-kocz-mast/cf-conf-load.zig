// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json, defaults if missing
// Flo: read file > refuse unknown keys > parse JSON > check ranges and lists > return Conf
// I/O: file path (aa-conf-main.json) > Conf struct (arena owned)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .sync = @as([]const []const u8, &.{ "NORMAL", "FULL", "EXTRA" }) };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-home-tena\\as-apps\\sa-sale\\ls-kocz-mast", data_dirz_unix: []const u8 = "~/.zz-base-home-tena/as-apps/sa-sale/ls-kocz-mast", busy_msec: u32 = 5000, sqli_sync_mode: []const u8 = "FULL", impo_batc_rows: u32 = 1000, impo_rows_maxz: u32 = 2000000, impo_errs_maxz: u32 = 10000, impo_file_maxz: u64 = 536870912, text_byte_maxz: u32 = 4096, list_rows_dflt: u32 = 50, list_rows_maxz: u32 = 1000,
plat_list: []const []const u8 = &.{ "tiktok", "facebook", "instagram", "youtube", "xiaohongshu" },
tier_list: []const []const u8 = &.{ "tiny", "nano", "micr", "midz", "macr", "mega" },
fee_maxz: i64 = 1000000000000, dlvr_maxz: u32 = 1000, dues_days_dflt: u32 = 30, hist_rows_view: u32 = 20,
inbx_dirz_wind: []const []const u8 = &.{ "E:\\.zz-base-home-tena\\as-apps\\mk-mark\\kf-kocz-find\\outbox", "E:\\.zz-base-home-tena\\as-apps\\mk-mark\\sd-kocz-ship\\outbox", "E:\\.zz-base-home-tena\\as-apps\\mk-mark\\cd-kocz-issu\\outbox" },
inbx_dirz_unix: []const []const u8 = &.{ "~/.zz-base-home-tena/as-apps/mk-mark/kf-kocz-find/outbox", "~/.zz-base-home-tena/as-apps/mk-mark/sd-kocz-ship/outbox", "~/.zz-base-home-tena/as-apps/mk-mark/cd-kocz-issu/outbox" },
outb_dirz: []const u8 = "outbox", outb_evnt_maxz: u32 = 1000 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
pub fn confKeyz(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; var iter = valu.object.iterator(); while (iter.next()) |item| { var known = false; inline for (@typeInfo(Conf).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, item.key_ptr.*)) known = true; } if (!known) return item.key_ptr.*; } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (confKeyz(allo, byte)) |keyz| { logz.logz("conf", .erro, "unknown config key", keyz, "fix the name or remove it"); return error.BadConfig; } const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch { logz.logz("conf", .erro, "config is not valid JSON or has a wrong value type", "aa-conf-main.json", "fix it or remove the file for defaults"); return error.BadConfig; }; try confChek(conf); return conf; }
fn inzzLisz(list: []const []const u8, item: []const u8) bool { for (list) |each| if (std.mem.eql(u8, each, item)) return true; return false; }
fn lowzOkay(text: []const u8, maxz: usize) bool { if (text.len == 0 or text.len > maxz) return false; for (text) |chrz| { if (!std.ascii.isLower(chrz) and !std.ascii.isDigit(chrz) and chrz != '_' and chrz != '-') return false; } return true; }
fn bad(why: []const u8) error{BadConfig} { logz.logz("conf", .erro, "bad config value", why, "see CONFIG.md for the allowed range"); return error.BadConfig; }
fn namesChek(list: []const []const u8, maxz: usize, what: []const u8) !void { if (list.len == 0 or list.len > 32) return bad(what); for (list, 0..) |item, indx| { if (!lowzOkay(item, maxz)) return bad(what); for (list[0..indx]) |prev| { if (std.mem.eql(u8, prev, item)) return bad(what); } } }
fn dirsChek(list: []const []const u8, what: []const u8) !void { if (list.len > 16) return bad(what); for (list) |item| { if (item.len == 0 or item.len > 400) return bad(what); } }
pub fn confChek(conf: Conf) !void { if (conf.data_dirz_wind.len == 0 or conf.data_dirz_unix.len == 0) return bad("data dir"); if (conf.busy_msec < 100 or conf.busy_msec > 600000) return bad("busy_msec"); if (!inzzLisz(CF.sync, conf.sqli_sync_mode)) return bad("sqli_sync_mode"); if (conf.impo_batc_rows == 0 or conf.impo_batc_rows > 100000 or conf.impo_rows_maxz == 0 or conf.impo_errs_maxz == 0 or conf.impo_file_maxz == 0) return bad("impo caps"); if (conf.text_byte_maxz < 16 or conf.text_byte_maxz > 65536) return bad("text_byte_maxz"); if (conf.list_rows_dflt == 0 or conf.list_rows_maxz == 0 or conf.list_rows_dflt > conf.list_rows_maxz) return bad("list rows");
try namesChek(conf.plat_list, 16, "plat_list"); try namesChek(conf.tier_list, 8, "tier_list");
if (conf.fee_maxz < 1 or conf.fee_maxz > 1000000000000000 or conf.dlvr_maxz == 0 or conf.dlvr_maxz > 100000 or conf.dues_days_dflt == 0 or conf.dues_days_dflt > 3650 or conf.hist_rows_view == 0 or conf.hist_rows_view > 1000) return bad("deal numbers");
try dirsChek(conf.inbx_dirz_wind, "inbx_dirz_wind"); try dirsChek(conf.inbx_dirz_unix, "inbx_dirz_unix");
if (!lowzOkay(conf.outb_dirz, 32) or conf.outb_evnt_maxz == 0 or conf.outb_evnt_maxz > 100000) return bad("outbox"); }
pub fn dataDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
pub fn inbxDirz(conf: Conf) []const []const u8 { return if (@import("builtin").os.tag == .windows) conf.inbx_dirz_wind else conf.inbx_dirz_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
