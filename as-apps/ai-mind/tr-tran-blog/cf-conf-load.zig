// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load aa-conf-main.json: data folder, site folder, local server url, timeouts, languages to skip
// Flo: read file (missing = defaults) > reject unknown keys > parse > range + loopback check
// I/O: path (caller) > Conf; error.BadConfig with a log line naming the key
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536 };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-home-tena\\as-apps\\ai-mind\\tr-tran-blog", data_dirz_unix: []const u8 = "~/.zz-base-home-tena/as-apps/ai-mind/tr-tran-blog", site_dirz_wind: []const u8 = "E:\\zz-base-home\\as-apps\\ws-webs\\aa-zown-dcom", site_dirz_unix: []const u8 = "~/zz-base-home/as-apps/ws-webs/aa-zown-dcom", serv_urlz: []const u8 = "http://127.0.0.1:8000", reqs_tmom: u32 = 180000, reqs_trys: u32 = 3, glos_name: []const u8 = "glossary-of-terms.json", skip_lang: []const []const u8 = &.{"en"}, sour_flor: []const u8 = "eng_Latn" };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
pub fn confKeyz(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; var iter = valu.object.iterator(); while (iter.next()) |item| { var known = false; inline for (@typeInfo(Conf).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, item.key_ptr.*)) known = true; } if (!known) return item.key_ptr.*; } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (confKeyz(allo, byte)) |keyz| { logz.logz("conf", .erro, "unknown config key", keyz, "fix the name or remove it"); return error.BadConfig; } const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch { logz.logz("conf", .erro, "config is not valid JSON or has a wrong value type", "aa-conf-main.json", "fix it or remove the file for defaults"); return error.BadConfig; }; try confChek(conf); return conf; }
fn rngz(valu: u32, lowz: u32, higz: u32) bool { return valu >= lowz and valu <= higz; }
pub fn loopUrl(urlz: []const u8) bool { return std.mem.startsWith(u8, urlz, "http://127.0.0.1:") or std.mem.startsWith(u8, urlz, "http://localhost:"); }
pub fn confChek(conf: Conf) !void { if (conf.data_dirz_wind.len == 0 or conf.data_dirz_unix.len == 0 or conf.site_dirz_wind.len == 0 or conf.site_dirz_unix.len == 0 or conf.glos_name.len == 0 or conf.sour_flor.len == 0) return error.BadConfig; if (!loopUrl(conf.serv_urlz) or std.mem.endsWith(u8, conf.serv_urlz, "/")) { logz.logz("conf", .erro, "serv_urlz must be a local http address without a trailing slash", conf.serv_urlz, "example: http://127.0.0.1:8000"); return error.BadConfig; } if (!rngz(conf.reqs_tmom, 1000, 1800000) or !rngz(conf.reqs_trys, 1, 10)) return error.BadConfig; if (std.mem.indexOfAny(u8, conf.glos_name, "/\\") != null) return error.BadConfig; }
pub fn dataDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
pub fn siteDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.site_dirz_wind else conf.site_dirz_unix; }
pub fn inLis(lisz: []const []const u8, word: []const u8) bool { for (lisz) |item| { if (std.mem.eql(u8, item, word)) return true; } return false; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
