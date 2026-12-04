// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json, safe defaults if missing
// Flo: read file > refuse unknown keys (top level and channel row) > parse JSON > check ranges, names, channels > return Conf
// I/O: file path (aa-conf-main.json) > Conf struct (arena owned)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .chnz = 64 };
pub const Chan = struct { chan_name: []const u8, open_hour: u8, close_hour: u8, tzof_mins: i32, cap_count: u32, cap_dayz: u32 };
const DFLT_CHAN = [_]Chan{ .{ .chan_name = "zalo_oa", .open_hour = 8, .close_hour = 21, .tzof_mins = 420, .cap_count = 3, .cap_dayz = 7 }, .{ .chan_name = "messenger", .open_hour = 7, .close_hour = 22, .tzof_mins = 420, .cap_count = 7, .cap_dayz = 7 }, .{ .chan_name = "email", .open_hour = 6, .close_hour = 23, .tzof_mins = 420, .cap_count = 2, .cap_dayz = 7 } };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-home-tena\\as-apps\\se-secu\\tm-hour-gate", data_dirz_unix: []const u8 = "~/.zz-base-home-tena/as-apps/se-secu/tm-hour-gate", ledg_byte_maxz: u64 = 268435456, chan_list: []const Chan = &DFLT_CHAN };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn knownKey(comptime Typz: type, keyz: []const u8) bool { inline for (@typeInfo(Typz).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, keyz)) return true; } return false; }
pub fn confKeyz(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; var iter = valu.object.iterator(); while (iter.next()) |item| { if (!knownKey(Conf, item.key_ptr.*)) return item.key_ptr.*; if (std.mem.eql(u8, item.key_ptr.*, "chan_list") and item.value_ptr.* == .array) { for (item.value_ptr.array.items) |row| { if (row != .object) continue; var it2 = row.object.iterator(); while (it2.next()) |pair| { if (!knownKey(Chan, pair.key_ptr.*)) return pair.key_ptr.*; } } } } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (confKeyz(allo, byte)) |keyz| { logz.logz("conf", .erro, "unknown config key", keyz, "fix the name or remove it"); return error.BadConfig; } const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch { logz.logz("conf", .erro, "config is not valid JSON or has a wrong value type", "aa-conf-main.json", "fix it or remove the file for defaults"); return error.BadConfig; }; try confChek(conf); return conf; }
pub fn nameOkay(name: []const u8) bool { if (name.len == 0 or name.len > 40) return false; for (name) |chrz| { if (!std.ascii.isLower(chrz) and !std.ascii.isDigit(chrz) and chrz != '_') return false; } return true; }
pub fn contOkay(cont: []const u8) bool { if (cont.len == 0 or cont.len > 80) return false; for (cont) |chrz| { if (!std.ascii.isAlphanumeric(chrz) and std.mem.indexOfScalar(u8, "_.:@+-", chrz) == null) return false; } return true; }
fn chanChek(row: Chan) !void { if (!nameOkay(row.chan_name) or row.open_hour > 23 or row.close_hour > 23 or row.cap_count == 0 or row.cap_count > 100000 or row.cap_dayz == 0 or row.cap_dayz > 3650 or row.tzof_mins < -720 or row.tzof_mins > 840) return error.BadConfig; }
pub fn confChek(conf: Conf) !void { if (conf.data_dirz_wind.len == 0 or conf.data_dirz_unix.len == 0) return error.BadConfig; if (conf.ledg_byte_maxz < 4096) return error.BadConfig;
if (conf.chan_list.len == 0 or conf.chan_list.len > CF.chnz) return error.BadConfig; for (conf.chan_list, 0..) |row, indx| { try chanChek(row); for (conf.chan_list[0..indx]) |prev| { if (std.mem.eql(u8, prev.chan_name, row.chan_name)) return error.BadConfig; } } }
pub fn chanFind(conf: Conf, name: []const u8) ?Chan { for (conf.chan_list) |row| { if (std.mem.eql(u8, row.chan_name, name)) return row; } return null; }
pub fn dataDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
