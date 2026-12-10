// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data folder, the hb-apps-stat DB, local time offset, debounce, escalation, quiet hours
// Flo: aa-conf-main.json (missing = defaults) > unknown-key check > parse > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .pathmax = 300 };
// dbnc_mins: an open alert waits this long, so a red that clears fast never alerts; esca_mins: still open this long = one more alert; quiet hours [quie_from, quie_toto) local: alerts wait for the end (equal = no quiet hours)
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-part\\as-apps\\mn-moni\\ax-aler-dedu", data_dirz_unix: []const u8 = "~/.zz-base-part/as-apps/mn-moni/ax-aler-dedu", hb_dbzz_wind: []const u8 = "E:\\.zz-base-part\\as-apps\\mn-moni\\hb-apps-stat\\hb-apps-stat.db", hb_dbzz_unix: []const u8 = "~/.zz-base-part/as-apps/mn-moni/hb-apps-stat/hb-apps-stat.db", utcz_mins: i32 = 420, dbnc_mins: u32 = 10, esca_mins: u32 = 120, quie_from: u32 = 22, quie_toto: u32 = 7, list_maxz: u32 = 50 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch |err3| { if (err3 == error.UnknownField) return bad("unknown config key", "aa-conf-main.json"); return bad("config is not valid JSON or has a wrong value type", "aa-conf-main.json"); }; try confChek(conf); return conf; }
fn rngz(valu: u32, lowz: u32, higz: u32) bool { return valu >= lowz and valu <= higz; }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_dirz_wind, conf.data_dirz_unix, conf.hb_dbzz_wind, conf.hb_dbzz_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("paths must be set, up to 300 characters", "data_dirz_* / hb_dbzz_*"); } if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins");
if (!rngz(conf.dbnc_mins, 0, 1440) or !rngz(conf.esca_mins, 0, 100_000) or conf.quie_from > 23 or conf.quie_toto > 23 or !rngz(conf.list_maxz, 1, 1000)) return bad("dbnc_mins 0-1440, esca_mins 0-100000 (0 = never), quie_from / quie_toto 0-23, list_maxz 1-1000", "dbnc_mins / esca_mins / quie_* / list_maxz"); }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
