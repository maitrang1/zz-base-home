// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json (partner folder, local time offset, gate tools, niches with their channels); defaults if the file is missing
// Flo: read file > refuse unknown keys (top, tools, niche, channel) > parse JSON > check ranges > return Conf
// I/O: file path (aa-conf-main.json) > Conf struct (arena owned); typed BadConfig with one log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 65536, .partmax = 100, .nichmax = 50, .chanmax = 20, .pathmax = 300 };
// one channel: the ai-labe-stam channel + kind
pub const Chan = struct { labl_chan: []const u8 = "facebook", labl_kind: []const u8 = "post" };
pub const Chns = std.json.ArrayHashMap(Chan);
pub const Nich = struct { chan_list: Chns = .{} };
pub const List = std.json.ArrayHashMap(Nich);
// the two gate tools (exe path or a name on PATH), per OS
pub const Tool = struct { lwcc: []const u8 = "lw-clai-chec", labe: []const u8 = "ai-labe-stam" };
pub const Conf = struct { data_loca_wind: []const u8 = "E:\\.zz-base-part", data_loca_unix: []const u8 = "~/.zz-base-part", part_iden: []const u8 = "", part_fold: []const u8 = "", utcz_mins: i32 = 420, tool_wind: Tool = .{}, tool_unix: Tool = .{}, tool_secs: u32 = 60, nich_list: List = .{}, list_maxz: u32 = 50 };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn bad(what: []const u8, keyz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, keyz, "fix aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
fn keyzOdd(comptime T: type, objz: std.json.ObjectMap) ?[]const u8 { var iter = objz.iterator(); while (iter.next()) |item| { var known = false; inline for (@typeInfo(T).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, item.key_ptr.*)) known = true; } if (!known) return item.key_ptr.*; } return null; }
fn subOdd(comptime T: type, objz: std.json.ObjectMap, keyz: []const u8) ?[]const u8 { const valu = objz.get(keyz) orelse return null; if (valu != .object) return null; return keyzOdd(T, valu.object); }
// json.ArrayHashMap does not refuse unknown keys inside a niche or a channel, so every level is checked here
fn keyzUnknown(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; if (keyzOdd(Conf, valu.object)) |keyz| return keyz; if (subOdd(Tool, valu.object, "tool_wind")) |keyz| return keyz; if (subOdd(Tool, valu.object, "tool_unix")) |keyz| return keyz; const list = valu.object.get("nich_list") orelse return null; if (list != .object) return null; var iter = list.object.iterator(); while (iter.next()) |item| { if (item.value_ptr.* != .object) continue; if (keyzOdd(Nich, item.value_ptr.object)) |keyz| return keyz; const chns = item.value_ptr.object.get("chan_list") orelse continue; if (chns != .object) continue; var itc = chns.object.iterator(); while (itc.next()) |one| { if (one.value_ptr.* == .object) { if (keyzOdd(Chan, one.value_ptr.object)) |keyz| return keyz; } } } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (keyzUnknown(allo, byte)) |keyz| return bad("unknown config key", keyz); const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("config is not valid JSON or has a wrong value type", "aa-conf-main.json"); try confChek(conf); return conf; }
fn rngz(valu: u32, lowz: u32, higz: u32) bool { return valu >= lowz and valu <= higz; }
pub fn idOk(idz: []const u8) bool { if (idz.len != 4) return false; for (idz) |chr| { if (chr < 'a' or chr > 'z') return false; } return true; }
pub fn partOk(text: []const u8) bool { if (text.len == 0 or text.len > CF.partmax) return false; for (text) |chr| { if (!std.ascii.isAlphanumeric(chr) and chr != '_' and chr != '-') return false; } return true; }
pub fn foldOk(text: []const u8) bool { if (text.len != 14 or text[4] != '/' or text[9] != '/') return false; const lead = "abc"; for (0..3) |ix| { const at = ix * 5; if (text[at] != lead[ix]) return false; for (text[at + 1 .. at + 4]) |chr| { if (!std.ascii.isDigit(chr)) return false; } } return true; }
pub fn partReady(conf: Conf) bool { return partOk(conf.part_iden) and foldOk(conf.part_fold); }
fn wordOk(text: []const u8) bool { if (text.len == 0 or text.len > 40) return false; for (text) |chr| { if (!std.ascii.isLower(chr) and chr != '_' and !std.ascii.isDigit(chr)) return false; } return true; }
fn chanOne(name: []const u8, chan: Chan) !void { if (!idOk(name)) return bad("channel id must be 4 lowercase letters", name); if (!wordOk(chan.labl_chan) or !wordOk(chan.labl_kind)) return bad("labl_chan and labl_kind are lowercase words", name); }
fn toolOk(tool: Tool) bool { for ([_][]const u8{ tool.lwcc, tool.labe }) |one| { if (one.len == 0 or one.len > CF.pathmax) return false; } return true; }
pub fn confChek(conf: Conf) !void { if (conf.data_loca_wind.len == 0 or conf.data_loca_unix.len == 0) return bad("data_loca_wind and data_loca_unix must be set", "data_loca_*"); if (conf.part_iden.len > 0 and !partOk(conf.part_iden)) return bad("part_iden has a bad character", "part_iden"); if (conf.part_fold.len > 0 and !foldOk(conf.part_fold)) return bad("part_fold must look like a000/b000/c000", "part_fold"); if (conf.utcz_mins < -720 or conf.utcz_mins > 840) return bad("utcz_mins must be -720 to 840 (minutes from UTC)", "utcz_mins");
if (!toolOk(conf.tool_wind) or !toolOk(conf.tool_unix)) return bad("tool paths must be set, up to 300 characters", "tool_wind / tool_unix"); if (!rngz(conf.tool_secs, 5, 600) or !rngz(conf.list_maxz, 1, 1000)) return bad("tool_secs 5-600, list_maxz 1-1000", "tool_secs / list_maxz");
if (conf.nich_list.map.count() > CF.nichmax) return bad("too many niches", "nich_list"); var iter = conf.nich_list.map.iterator(); while (iter.next()) |item| { if (!idOk(item.key_ptr.*)) return bad("niche id must be 4 lowercase letters", item.key_ptr.*); const chns = item.value_ptr.chan_list.map; if (chns.count() == 0 or chns.count() > CF.chanmax) return bad("chan_list needs 1-20 channels", item.key_ptr.*); var itc = chns.iterator(); while (itc.next()) |one| try chanOne(one.key_ptr.*, one.value_ptr.*); } }
pub fn nichFind(conf: Conf, idz: []const u8) !Nich { return conf.nich_list.map.get(idz) orelse { logz.logz("conf", .erro, "niche not in nich_list", idz, "add it to nich_list in aa-conf-main.json (see CONFIG.md)"); return error.NoNich; }; }
pub fn nichIds(allo: std.mem.Allocator, conf: Conf) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; var iter = conf.nich_list.map.iterator(); while (iter.next()) |item| try outp.append(allo, item.key_ptr.*); return outp.items; }
pub fn dataRoot(conf: Conf, windows: bool) []const u8 { return if (windows) conf.data_loca_wind else conf.data_loca_unix; }
pub fn toolOf(conf: Conf, windows: bool) Tool { return if (windows) conf.tool_wind else conf.tool_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
