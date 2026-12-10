// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: our data folder, the data root to back up, the backup folder, the one trash folder, sets kept, folder names skipped, size cap, local time
// Flo: aa-conf-main.json (missing = defaults) > parse (unknown keys refused) > range and path checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .pathmax = 300, .namemax = 60, .skipmax = 50 };
pub const SKIP = [_][]const u8{ "prof", "bkup", ".git", ".zig-cache", "zig-cache", "zig-out", "zz-dele-auto", "node_modules" };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-part\\as-apps\\da-data\\db-data-back", data_dirz_unix: []const u8 = "~/.zz-base-part/as-apps/da-data/db-data-back", tena_root_wind: []const u8 = "E:\\.zz-base-part", tena_root_unix: []const u8 = "~/.zz-base-part", back_dirz_wind: []const u8 = "E:\\.zz-base-part\\as-apps\\da-data\\db-data-back\\back", back_dirz_unix: []const u8 = "~/.zz-base-part/as-apps/da-data/db-data-back/back", trsh_dirz_wind: []const u8 = "E:\\zz-base-home\\zz-dele-auto", trsh_dirz_unix: []const u8 = "~/zz-base-home/zz-dele-auto", keep_sets: u32 = 7, skip_list: []const []const u8 = &SKIP, size_maxz_mb: u32 = 4096, utcz_mins: i32 = 420, list_maxz: u32 = 100 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON, has an unknown key or a wrong value type", "aa-conf-main.json"); try confChek(conf); return conf; }
fn rngz(valu: u32, lowz: u32, higz: u32) bool { return valu >= lowz and valu <= higz; }
// a skipped folder name: one name (no '/' '\' ':'), 1-60 characters
pub fn skipOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.namemax) return false; return std.mem.indexOfAny(u8, text, "/\\:") == null and !std.mem.eql(u8, text, ".") and !std.mem.eql(u8, text, ".."); }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_dirz_wind, conf.data_dirz_unix, conf.tena_root_wind, conf.tena_root_unix, conf.back_dirz_wind, conf.back_dirz_unix, conf.trsh_dirz_wind, conf.trsh_dirz_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("folders must be set, up to 300 characters", "data_dirz_* / tena_root_* / back_dirz_* / trsh_dirz_*"); } for ([_][]const u8{ conf.trsh_dirz_wind, conf.trsh_dirz_unix }) |one| { if (!std.mem.eql(u8, std.fs.path.basename(one), "zz-dele-auto")) return bad("trsh_dirz_* must be the repo's one zz-dele-auto folder", "trsh_dirz_*"); }
if (!rngz(conf.keep_sets, 1, 365)) return bad("keep_sets 1-365 (daily sets kept)", "keep_sets"); if (!rngz(conf.size_maxz_mb, 1, 1_048_576)) return bad("size_maxz_mb 1-1048576", "size_maxz_mb"); if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins"); if (!rngz(conf.list_maxz, 1, 1000)) return bad("list_maxz 1-1000", "list_maxz");
if (conf.skip_list.len > CF.skipmax) return bad("at most 50 skipped folder names", "skip_list"); for (conf.skip_list) |one| { if (!skipOk(one)) return bad("skip_list: folder names only (no '/', '\\' or ':'), up to 60", one); } }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
