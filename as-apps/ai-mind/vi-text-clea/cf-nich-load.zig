// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Niche list of aa-conf-main.json (nich_list): one entry per niche, named, no built-in niche
// Flo: id check (4 lowercase letters) > thread list or word list present > limits > private codes > lookup by id
// I/O: nich_list map (caller) > Nich (lists point into the config arena); errors typed, one log line each
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .idlen = 4, .nichmax = 50, .listmax = 200, .thrmax = 200, .wrdmax = 64, .teenmax = 1024 };
pub const Nich = struct { thre: []const []const u8 = &.{}, word: []const []const u8 = &.{}, word_newz: []const []const u8 = &.{}, priv: std.json.ArrayHashMap([]const []const u8) = .{}, teen: []const u8 = "" };
pub const List = std.json.ArrayHashMap(Nich);
pub fn idOk(idz: []const u8) bool { if (idz.len != CF.idlen) return false; for (idz) |chr| { if (chr < 'a' or chr > 'z') return false; } return true; }
fn bad(what: []const u8, idz: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, idz, "fix nich_list in aa-conf-main.json (see CONFIG.md)"); return error.BadConfig; }
fn privChek(priv: std.StringArrayHashMapUnmanaged([]const []const u8)) bool { if (priv.count() > CF.listmax) return false; var iter = priv.iterator(); while (iter.next()) |item| { if (item.key_ptr.*.len == 0 or item.key_ptr.*.len > CF.thrmax or item.value_ptr.*.len > CF.listmax) return false; for (item.value_ptr.*) |code| { if (code.len == 0 or code.len > CF.wrdmax) return false; } } return true; }
fn listChek(list: []const []const u8, maxl: usize) bool { if (list.len > CF.listmax) return false; for (list) |item| { if (item.len == 0 or item.len > maxl) return false; } return true; }
pub fn nichChek(list: List) !void { if (list.map.count() > CF.nichmax) return bad("too many niches", "nich_list"); var iter = list.map.iterator(); while (iter.next()) |item| { const idz = item.key_ptr.*; const nic = item.value_ptr.*; if (!idOk(idz)) return bad("niche id must be 4 lowercase letters", idz); if (nic.thre.len == 0 and nic.word.len == 0) return bad("niche needs thre or word (an empty niche would take every message)", idz); if (!listChek(nic.thre, CF.thrmax) or !listChek(nic.word, CF.wrdmax)) return bad("niche thre or word list is too long or has an empty or long item", idz); if (!listChek(nic.word_newz, CF.wrdmax) or (nic.word_newz.len > 0 and nic.word.len == 0)) return bad("niche word_newz needs word and short, non-empty items (it only adds to word)", idz); if (!privChek(nic.priv.map)) return bad("niche priv is too big or has an empty or long item", idz); if (nic.teen.len > CF.teenmax) return bad("niche teen path is too long", idz); } }
// the gate's words: word + word_newz; word_newz stays out of the settings fingerprint (it only lets more new messages in)
pub fn gateWords(allo: std.mem.Allocator, nic: Nich) ![]const []const u8 { return std.mem.concat(allo, []const u8, &.{ nic.word, nic.word_newz }); }
pub fn nichFind(list: List, idz: []const u8) !Nich { return list.map.get(idz) orelse { logz.logz("conf", .erro, "niche not in nich_list", idz, "add it to nich_list in aa-conf-main.json (see CONFIG.md)"); return error.NoNich; }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
