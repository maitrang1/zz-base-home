// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Settings: data folder, repo root, hub log folder, local time offset, timeout, the apps to check (app folder + read-only status args) and the hub jobs to watch (minutes before a job counts as stale)
// Flo: aa-conf-main.json (missing = defaults) > unknown-key check (top, app, job) > parse > range checks
// I/O: JSON file > Conf; BadConfig with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .listmax = 200, .pathmax = 300, .argmax = 10, .argl = 100, .namemax = 40 };
// one app: its folder from the repo root (the exe is <folder>/zig-out/bin/<last part>), and the read-only command that prints JSON
pub const App = struct { path: []const u8 = "", argz: []const []const u8 = &.{ "stat", "--json" } };
pub const Appz = std.json.ArrayHashMap(App);
// one hub job or chain step: red when its last run failed, or ran longer ago than stal_mins
pub const Job = struct { stal_mins: u32 = 60 };
pub const Jobz = std.json.ArrayHashMap(Job);
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-part\\as-apps\\mn-moni\\hb-apps-stat", data_dirz_unix: []const u8 = "~/.zz-base-part/as-apps/mn-moni/hb-apps-stat", repo_wind: []const u8 = "E:\\zz-base-home", repo_unix: []const u8 = "~/zz-base-home", hub_logz_wind: []const u8 = "E:\\.zz-base-part\\ac-auto-task\\task-log", hub_logz_unix: []const u8 = "~/.zz-base-part/ac-auto-task/task-log", utcz_mins: i32 = 420, tool_secs: u32 = 30, list_maxz: u32 = 100, appz_list: Appz = .{}, jobz_list: Jobz = .{} };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
fn keyzOdd(comptime T: type, objz: std.json.ObjectMap) ?[]const u8 { var iter = objz.iterator(); while (iter.next()) |item| { var known = false; inline for (@typeInfo(T).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, item.key_ptr.*)) known = true; } if (!known) return item.key_ptr.*; } return null; }
fn listOdd(comptime T: type, objz: std.json.ObjectMap, keyz: []const u8) ?[]const u8 { const list = objz.get(keyz) orelse return null; if (list != .object) return null; var iter = list.object.iterator(); while (iter.next()) |item| { if (item.value_ptr.* == .object) { if (keyzOdd(T, item.value_ptr.object)) |odd| return odd; } } return null; }
// json.ArrayHashMap does not refuse unknown keys inside an app or a job, so every level is checked here
fn keyzUnknown(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; if (keyzOdd(Conf, valu.object)) |keyz| return keyz; if (listOdd(App, valu.object, "appz_list")) |keyz| return keyz; return listOdd(Job, valu.object, "jobz_list"); }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (keyzUnknown(allo, byte)) |keyz| return bad("unknown config key", keyz); const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON or has a wrong value type", "aa-conf-main.json"); try confChek(conf); return conf; }
fn rngz(valu: u32, lowz: u32, higz: u32) bool { return valu >= lowz and valu <= higz; }
// app or job name: lowercase letters, digits and '-', 1-40 characters
pub fn nameOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.namemax) return false; for (text) |chr| { if (!std.ascii.isLower(chr) and !std.ascii.isDigit(chr) and chr != '-') return false; } return true; }
fn pathOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.pathmax) return false; if (std.mem.indexOf(u8, text, "..") != null) return false; return text[0] != '/' and text[0] != '\\' and std.mem.indexOfScalar(u8, text, ':') == null; }
fn appOne(name: []const u8, app: App) !void { if (!nameOk(name)) return bad("app name: lowercase letters, digits and '-', up to 40", name); if (!pathOk(app.path)) return bad("app path: a folder under the repo root, no '..', up to 300 characters", name); if (app.argz.len == 0 or app.argz.len > CF.argmax) return bad("argz: 1-10 words (a read-only status command)", name); for (app.argz) |one| { if (one.len == 0 or one.len > CF.argl or std.mem.eql(u8, one, "--live")) return bad("argz words are 1-100 characters and never --live", name); } }
pub fn confChek(conf: Conf) !void { for ([_][]const u8{ conf.data_dirz_wind, conf.data_dirz_unix, conf.repo_wind, conf.repo_unix, conf.hub_logz_wind, conf.hub_logz_unix }) |one| { if (one.len == 0 or one.len > CF.pathmax) return bad("folders must be set, up to 300 characters", "data_dirz_* / repo_* / hub_logz_*"); } if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins");
if (!rngz(conf.tool_secs, 5, 600) or !rngz(conf.list_maxz, 1, 1000)) return bad("tool_secs 5-600, list_maxz 1-1000", "tool_secs / list_maxz"); if (conf.appz_list.map.count() > CF.listmax or conf.jobz_list.map.count() > CF.listmax) return bad("at most 200 apps and 200 jobs", "appz_list / jobz_list");
var iter = conf.appz_list.map.iterator(); while (iter.next()) |item| try appOne(item.key_ptr.*, item.value_ptr.*); var itj = conf.jobz_list.map.iterator(); while (itj.next()) |item| { if (!nameOk(item.key_ptr.*)) return bad("job name: lowercase letters, digits and '-', up to 40", item.key_ptr.*); if (!rngz(item.value_ptr.stal_mins, 1, 100_000)) return bad("stal_mins 1-100000", item.key_ptr.*); } }
pub fn pick(windows: bool, wind: []const u8, unix: []const u8) []const u8 { return if (windows) wind else unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
