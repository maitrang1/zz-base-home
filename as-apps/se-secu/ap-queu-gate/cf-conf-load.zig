// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json, safe defaults if missing
// Flo: read file > refuse unknown keys (top level and kind row) > parse JSON > check ranges, names, kinds, approvers > return Conf
// I/O: file path (aa-conf-main.json) > Conf struct (arena owned)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 262144, .ttlz = 604800, .kndz = 64, .aprz = 32 };
pub const Kind = struct { kind_name: []const u8, ttl_secs: u32, note: []const u8 = "" };
const DFLT_KIND = [_]Kind{ .{ .kind_name = "money", .ttl_secs = 14400, .note = "spend, refund, payout" }, .{ .kind_name = "publish", .ttl_secs = 86400, .note = "post or send to everyone" }, .{ .kind_name = "ai_copy", .ttl_secs = 259200, .note = "QA of AI-written copy before use" }, .{ .kind_name = "delete", .ttl_secs = 3600, .note = "remove data or content" } };
const DFLT_APPR = [_][]const u8{"owner"};
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-home-tena\\as-apps\\se-secu\\ap-queu-gate", data_dirz_unix: []const u8 = "~/.zz-base-home-tena/as-apps/se-secu/ap-queu-gate", body_byte_maxz: u32 = 262144, ledg_byte_maxz: u64 = 268435456, take_secs_maxz: u32 = 3600, appr_list: []const []const u8 = &DFLT_APPR, kind_list: []const Kind = &DFLT_KIND };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn knownKey(comptime Typz: type, keyz: []const u8) bool { inline for (@typeInfo(Typz).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, keyz)) return true; } return false; }
pub fn confKeyz(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; var iter = valu.object.iterator(); while (iter.next()) |item| { if (!knownKey(Conf, item.key_ptr.*)) return item.key_ptr.*; if (std.mem.eql(u8, item.key_ptr.*, "kind_list") and item.value_ptr.* == .array) { for (item.value_ptr.array.items) |row| { if (row != .object) continue; var it2 = row.object.iterator(); while (it2.next()) |pair| { if (!knownKey(Kind, pair.key_ptr.*)) return pair.key_ptr.*; } } } } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (confKeyz(allo, byte)) |keyz| { logz.logz("conf", .erro, "unknown config key", keyz, "fix the name or remove it"); return error.BadConfig; } const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch { logz.logz("conf", .erro, "config is not valid JSON or has a wrong value type", "aa-conf-main.json", "fix it or remove the file for defaults"); return error.BadConfig; }; try confChek(conf); return conf; }
fn charsOkay(name: []const u8, extra: []const u8, maxz: usize) bool { if (name.len == 0 or name.len > maxz) return false; for (name) |chrz| { if (!std.ascii.isLower(chrz) and !std.ascii.isDigit(chrz) and std.mem.indexOfScalar(u8, extra, chrz) == null) return false; } return true; }
pub fn kindOkay(name: []const u8) bool { return charsOkay(name, "_", 40); }
pub fn nameOkay(name: []const u8) bool { return charsOkay(name, "_-", 40); }
pub fn textOkay(text: []const u8, maxz: usize) bool { if (text.len > maxz or !std.unicode.utf8ValidateSlice(text)) return false; for (text) |chrz| { if (chrz < 32 or chrz == 127) return false; } return true; }
fn kindChek(row: Kind) !void { if (!kindOkay(row.kind_name) or row.ttl_secs == 0 or row.ttl_secs > CF.ttlz or !textOkay(row.note, 200)) return error.BadConfig; }
pub fn confChek(conf: Conf) !void { if (conf.data_dirz_wind.len == 0 or conf.data_dirz_unix.len == 0) return error.BadConfig; if (conf.body_byte_maxz == 0 or conf.body_byte_maxz > 16777216) return error.BadConfig; if (conf.ledg_byte_maxz < 4096) return error.BadConfig; if (conf.take_secs_maxz < 60 or conf.take_secs_maxz > 86400) return error.BadConfig;
if (conf.appr_list.len == 0 or conf.appr_list.len > CF.aprz) return error.BadConfig; for (conf.appr_list, 0..) |name, indx| { if (!nameOkay(name)) return error.BadConfig; for (conf.appr_list[0..indx]) |prev| { if (std.mem.eql(u8, prev, name)) return error.BadConfig; } }
if (conf.kind_list.len == 0 or conf.kind_list.len > CF.kndz) return error.BadConfig; for (conf.kind_list, 0..) |row, indx| { try kindChek(row); for (conf.kind_list[0..indx]) |prev| { if (std.mem.eql(u8, prev.kind_name, row.kind_name)) return error.BadConfig; } } }
pub fn kindFind(conf: Conf, name: []const u8) ?Kind { for (conf.kind_list) |row| { if (std.mem.eql(u8, row.kind_name, name)) return row; } return null; }
pub fn apprOkay(conf: Conf, name: []const u8) bool { for (conf.appr_list) |each| { if (std.mem.eql(u8, each, name)) return true; } return false; }
pub fn dataDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
