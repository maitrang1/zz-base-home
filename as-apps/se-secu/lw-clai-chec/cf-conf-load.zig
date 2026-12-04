// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json, defaults if missing
// Flo: read file > refuse unknown keys (top level and per rule) > parse JSON > check ranges and words > return Conf
// I/O: file path (aa-conf-main.json) > Conf struct (arena owned)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const fldz = @import("ru-text-fold.zig");
const CF = .{ .maxz = 262144, .sevz = @as([]const []const u8, &.{ "flag", "bloc" }) };
pub const Rule = struct { word: []const u8, sevz: []const u8, note: []const u8 = "" };
const DFLT_BANZ = [_]Rule{
.{ .word = "cure", .sevz = "bloc", .note = "medical cure claim" },
.{ .word = "cures", .sevz = "bloc", .note = "medical cure claim" },
.{ .word = "cured", .sevz = "bloc", .note = "medical cure claim" },
.{ .word = "chữa khỏi", .sevz = "bloc", .note = "medical cure claim, Vietnamese" },
.{ .word = "chữa dứt điểm", .sevz = "bloc", .note = "medical cure claim, Vietnamese" },
.{ .word = "fda approved", .sevz = "bloc", .note = "approval claim needing real proof" },
.{ .word = "#1", .sevz = "flag", .note = "unverifiable ranking claim" },
.{ .word = "number 1", .sevz = "flag", .note = "unverifiable ranking claim" },
.{ .word = "số 1", .sevz = "flag", .note = "unverifiable ranking claim, Vietnamese" },
.{ .word = "guaranteed", .sevz = "flag", .note = "guarantee claim needs real proof" },
.{ .word = "cam kết", .sevz = "flag", .note = "guarantee claim, Vietnamese" },
.{ .word = "100%", .sevz = "flag", .note = "absolute claim needs real proof" },
.{ .word = "best in", .sevz = "flag", .note = "unverifiable superlative claim" },
.{ .word = "tốt nhất", .sevz = "flag", .note = "unverifiable superlative claim, Vietnamese" },
};
const DFLT_SAFZ = [_][]const u8{ "100% cotton", "100% polyester", "100% wool" };
pub const Conf = struct { data_dirz_wind: []const u8 = "E:\\.zz-base-home-tena\\as-apps\\se-secu\\lw-clai-chec", data_dirz_unix: []const u8 = "~/.zz-base-home-tena/as-apps/se-secu/lw-clai-chec", text_byte_maxz: u32 = 65536, audi_byte_maxz: u64 = 52428800, banz_list: []const Rule = &DFLT_BANZ, safz_list: []const []const u8 = &DFLT_SAFZ };
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return err3; }; return confPars(allo, byte); }
fn knownKey(comptime Typz: type, keyz: []const u8) bool { inline for (@typeInfo(Typz).@"struct".field_names) |fnam| { if (std.mem.eql(u8, fnam, keyz)) return true; } return false; }
pub fn confKeyz(allo: std.mem.Allocator, byte: []const u8) ?[]const u8 { const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}) catch return null; if (valu != .object) return null; var iter = valu.object.iterator(); while (iter.next()) |item| { if (!knownKey(Conf, item.key_ptr.*)) return item.key_ptr.*; if (std.mem.eql(u8, item.key_ptr.*, "banz_list") and item.value_ptr.* == .array) { for (item.value_ptr.array.items) |row| { if (row != .object) continue; var it2 = row.object.iterator(); while (it2.next()) |pair| { if (!knownKey(Rule, pair.key_ptr.*)) return pair.key_ptr.*; } } } } return null; }
pub fn confPars(allo: std.mem.Allocator, byte: []const u8) !Conf { if (confKeyz(allo, byte)) |keyz| { logz.logz("conf", .erro, "unknown config key", keyz, "fix the name or remove it"); return error.BadConfig; } const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch { logz.logz("conf", .erro, "config is not valid JSON or has a wrong value type", "aa-conf-main.json", "fix it or remove the file for defaults"); return error.BadConfig; }; try confChek(conf); return conf; }
fn inzzLisz(list: []const []const u8, item: []const u8) bool { for (list) |each| if (std.mem.eql(u8, each, item)) return true; return false; }
fn foldBuf(buff: []u8, word: []const u8) ?[]const u8 { var fbaz = std.heap.FixedBufferAllocator.init(buff); const outp = fldz.fold(fbaz.allocator(), word) catch return null; return if (outp.len > 0) outp else null; } // fold output never exceeds input, so 1 KB covers an 80-byte phrase
fn wordOkay(word: []const u8) bool { if (word.len == 0 or word.len > 80 or !std.unicode.utf8ValidateSlice(word)) return false; var buff: [1024]u8 = undefined; return foldBuf(&buff, word) != null; } // a phrase that folds to nothing could never match
fn sameFold(one: []const u8, two: []const u8) bool { var buf1: [1024]u8 = undefined; var buf2: [1024]u8 = undefined; const aaa1 = foldBuf(&buf1, one) orelse return false; const bbb2 = foldBuf(&buf2, two) orelse return false; return std.mem.eql(u8, aaa1, bbb2); }
fn ruleChek(rule: Rule) !void { if (!wordOkay(rule.word)) return error.BadConfig; if (!inzzLisz(CF.sevz, rule.sevz)) return error.BadConfig; if (rule.note.len > 200 or !std.unicode.utf8ValidateSlice(rule.note)) return error.BadConfig; }
pub fn confChek(conf: Conf) !void { if (conf.data_dirz_wind.len == 0 or conf.data_dirz_unix.len == 0) return error.BadConfig; if (conf.text_byte_maxz == 0 or conf.text_byte_maxz > 1048576) return error.BadConfig; if (conf.audi_byte_maxz < 4096) return error.BadConfig; if (conf.banz_list.len == 0) return error.BadConfig; for (conf.banz_list, 0..) |rule, indx| { try ruleChek(rule); for (conf.banz_list[0..indx]) |prev| { if (sameFold(prev.word, rule.word)) return error.BadConfig; } }
for (conf.safz_list, 0..) |safe, indx| { if (!wordOkay(safe)) return error.BadConfig; for (conf.safz_list[0..indx]) |prev| { if (sameFold(prev, safe)) return error.BadConfig; } for (conf.banz_list) |rule| { if (sameFold(rule.word, safe)) return error.BadConfig; } } } // a safe phrase equal to a banned one would clear it everywhere
pub fn dataDirz(conf: Conf) []const u8 { return if (@import("builtin").os.tag == .windows) conf.data_dirz_wind else conf.data_dirz_unix; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
