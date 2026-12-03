// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json, defaults if missing
// Flo: read file > refuse unknown keys > parse JSON > check ranges and names > return Conf
// I/O: file path (aa-conf-main.json) > Conf struct (arena owned)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536 };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-home-tena\\as-apps\\se-secu\\cn-cons-ledg", data_dirz_unix: []const u8 = "~/.zz-base-home-tena/as-apps/se-secu/cn-cons-ledg", word_byte_maxz: u32 = 1000, ledg_byte_maxz: u64 = 268435456, expi_dayz: u32 = 0, chan_list: []const []const u8 = &.{ "zalo_oa", "zalo_zns", "messenger", "email", "sms" }, purp_list: []const []const u8 = &.{ "mark", "care", "news" } };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn knownKey(comptime Typz: type, keyz: []const u8) bool { inline for (@typeInfo(Typz).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, keyz)) return true; } return false; }
pub fn confKeyz(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; var iter = valu.object.iterator(); while (iter.next()) |item| { if (!knownKey(Conf, item.key_ptr.*)) return item.key_ptr.*; } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (confKeyz(allo, byte)) |keyz| { logz.logz("conf", .erro, "unknown config key", keyz, "fix the name or remove it"); return error.BadConfig; } const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch { logz.logz("conf", .erro, "config is not valid JSON or has a wrong value type", "aa-conf-main.json", "fix it or remove the file for defaults"); return error.BadConfig; }; try confChek(conf); return conf; }
pub fn nameOkay(name: []const u8) bool { if (name.len == 0 or name.len > 40) return false; for (name) |chrz| { if (!std.ascii.isLower(chrz) and !std.ascii.isDigit(chrz) and chrz != '_') return false; } return true; }
fn listChek(list: []const []const u8) !void { if (list.len == 0) return error.BadConfig; for (list, 0..) |name, indx| { if (!nameOkay(name)) return error.BadConfig; for (list[0..indx]) |prev| { if (std.mem.eql(u8, prev, name)) return error.BadConfig; } } }
pub fn confChek(conf: Conf) !void { if (conf.data_dirz_wind.len == 0 or conf.data_dirz_unix.len == 0) return error.BadConfig; if (conf.word_byte_maxz == 0 or conf.word_byte_maxz > 8000) return error.BadConfig; if (conf.ledg_byte_maxz < 4096) return error.BadConfig; if (conf.expi_dayz > 36500) return error.BadConfig; try listChek(conf.chan_list); try listChek(conf.purp_list); }
pub fn inLis(list: []const []const u8, name: []const u8) bool { for (list) |each| { if (std.mem.eql(u8, each, name)) return true; } return false; }
pub fn dataDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
