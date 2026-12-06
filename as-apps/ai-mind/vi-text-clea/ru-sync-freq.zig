// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Count short vowel-less chat abbreviations (bstp, dk, tr) the word list does not know yet
// Flo: open source read-only > each text message > clean > cars gate > ASCII letter runs of 2-6 with no vowel and no digit or accent next to them, not a private code of that sender (cars) > count > sort
// I/O: za-zalo-mess st-mess-rawz.db (read-only) > top tokens with counts (arena owned); writes nothing
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dicz = @import("st-teen-dict.zig"); const pipe = @import("ru-text-pipe.zig"); const gate = @import("ru-sync-gate.zig");
const CF = .{ .schv = 2, .sel = "SELECT thre_iden, text, from_iden FROM mess WHERE kind != 'recl' AND text != '';", .minz = 2, .maxz = 6, .vowl = "aeiouy" };
pub const Tok = struct { tok: []const u8, cnt: u32 };
pub const Resu = struct { rows: u32, top: []const Tok };
pub const Args = struct { allo: std.mem.Allocator, srcz: [:0]const u8, conf: cfgz.Conf, dict: *const dicz.Dict, cars: bool };
fn noVowl(word: []const u8) bool { for (word) |chr| { if (std.mem.indexOfScalar(u8, CF.vowl, std.ascii.toLower(chr)) != null) return false; } return true; }
fn privHas(priv: []const []const u8, word: []const u8) bool { for (priv) |code| { if (std.ascii.eqlIgnoreCase(code, word)) return true; } return false; }
fn tokScan(allo: std.mem.Allocator, text: []const u8, dict: *const dicz.Dict, priv: []const []const u8, seen: *std.StringHashMap(u32)) !void { var idx: usize = 0; while (idx < text.len) { if (!std.ascii.isAlphabetic(text[idx])) { idx += 1; continue; } const strt = idx; while (idx < text.len and std.ascii.isAlphabetic(text[idx])) idx += 1; const lenz = idx - strt; if (lenz < CF.minz or lenz > CF.maxz) continue; if (strt > 0 and (std.ascii.isDigit(text[strt - 1]) or text[strt - 1] >= 0x80)) continue; if (idx < text.len and (std.ascii.isDigit(text[idx]) or text[idx] >= 0x80)) continue;
if (!noVowl(text[strt..idx]) or privHas(priv, text[strt..idx])) continue; const low = try std.ascii.allocLowerString(allo, text[strt..idx]); if (dict.contains(low)) { allo.free(low); continue; } const slot = try seen.getOrPut(low); if (slot.found_existing) { allo.free(low); slot.value_ptr.* += 1; } else slot.value_ptr.* = 1; } }
fn moreTok(_: void, lhs: Tok, rhs: Tok) bool { if (lhs.cnt != rhs.cnt) return lhs.cnt > rhs.cnt; return std.mem.lessThan(u8, lhs.tok, rhs.tok); }
pub fn freqRun(a: Args) !Resu { var src = sq.Db.openRo(a.srcz) catch return error.NoSource; defer src.close(); const verz = src.verGet() catch return error.SrcSchema; if (verz != CF.schv) return error.SrcSchema;
var sel = try src.prep(CF.sel); defer sel.fini(); var aren = std.heap.ArenaAllocator.init(a.allo); defer aren.deinit(); const gat = try gate.gateMake(a.allo, a.conf.cars_thre, a.conf.cars_words); var seen = std.StringHashMap(u32).init(a.allo); var rows: u32 = 0;
while (try sel.step()) { _ = aren.reset(.retain_capacity); const allo = aren.allocator(); const text = sel.colText(1); if (text.len > a.conf.text_byte_maxz) continue; const res = try pipe.cleaRun(allo, a.conf, a.dict, text); if (a.cars and !try gate.pass(gat, allo, sel.colText(0), res.text)) continue; rows += 1; const priv: []const []const u8 = if (a.cars) a.conf.cars_priv.map.get(sel.colText(2)) orelse &.{} else &.{}; try tokScan(a.allo, res.text, a.dict, priv, &seen); }
var list: std.ArrayList(Tok) = .empty; var iter = seen.iterator(); while (iter.next()) |item| try list.append(a.allo, .{ .tok = item.key_ptr.*, .cnt = item.value_ptr.* }); std.mem.sort(Tok, list.items, {}, moreTok); const keep = @min(list.items.len, a.conf.freq_topz); return .{ .rows = rows, .top = list.items[0..keep] }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
