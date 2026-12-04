// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json, defaults if missing
// Flo: read file > refuse unknown keys > parse JSON > check ranges > return Conf
// I/O: file path (aa-conf-main.json) > Conf struct (arena owned)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .sync = @as([]const []const u8, &.{ "NORMAL", "FULL", "EXTRA" }) };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-home-tena\\as-apps\\ch-chat\\hf-huma-queu", data_dirz_unix: []const u8 = "~/.zz-base-home-tena/as-apps/ch-chat/hf-huma-queu", busy_msec: u32 = 5000, sqli_sync_dire: []const u8 = "FULL", ctxz_byte_maxz: u32 = 300, rsnz_byte_maxz: u32 = 80, ownr_byte_maxz: u32 = 64, idzz_byte_maxz: u32 = 128, list_rows_dflt: u32 = 50, list_rows_maxz: u32 = 1000, outb_rows_maxz: u32 = 500 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
pub fn confKeyz(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; var iter = valu.object.iterator(); while (iter.next()) |item| { var known = false; inline for (@typeInfo(Conf).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, item.key_ptr.*)) known = true; } if (!known) return item.key_ptr.*; } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (confKeyz(allo, byte)) |keyz| { logz.logz("conf", .erro, "unknown config key", keyz, "fix the name or remove it"); return error.BadConfig; } const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch { logz.logz("conf", .erro, "config is not valid JSON or has a wrong value type", "aa-conf-main.json", "fix it or remove the file for defaults"); return error.BadConfig; }; try confChek(conf); return conf; }
fn inzzLisz(list: []const []const u8, item: []const u8) bool { for (list) |each| if (std.mem.eql(u8, each, item)) return true; return false; }
fn rngz(valu: u32, lowz: u32, higz: u32) bool { return valu >= lowz and valu <= higz; }
pub fn confChek(conf: Conf) !void { if (conf.data_dirz_wind.len == 0 or conf.data_dirz_unix.len == 0) return error.BadConfig; if (!rngz(conf.busy_msec, 100, 600000)) return error.BadConfig; if (!inzzLisz(CF.sync, conf.sqli_sync_dire)) return error.BadConfig; if (!rngz(conf.ctxz_byte_maxz, 1, 4096) or !rngz(conf.rsnz_byte_maxz, 1, 512) or !rngz(conf.ownr_byte_maxz, 1, 512) or !rngz(conf.idzz_byte_maxz, 1, 512)) return error.BadConfig; if (conf.list_rows_dflt == 0 or conf.list_rows_maxz == 0 or conf.list_rows_dflt > conf.list_rows_maxz or conf.outb_rows_maxz == 0) return error.BadConfig; }
pub fn dataDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
