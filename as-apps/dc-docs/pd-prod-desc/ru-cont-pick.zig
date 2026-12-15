// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The last caption line (price, contact, code): each car gets one pattern of ru-cont-mauz, filled by us, never by AI
// Flo: cont_pick on > one pattern per car by hash (stable; a new pattern moves few cars) > swap the draft's last paragraph
// I/O: Nich + draft text (caller) > same text with the picked line (arena owned); pure, no disk
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const mauz = @import("ru-cont-mauz.zig");
const CF = .{ .gapz = "\n\n", .slot = [_][]const u8{ "{giá}", "{cont}", "{code}" } };
pub fn mauOf(list: []const []const u8, publ: []const u8) []const u8 { var best: []const u8 = ""; var high: u64 = 0; for (list) |one| { var hash = std.hash.Wyhash.init(0); hash.update(publ); hash.update("\x00"); hash.update(one); const got = hash.final(); if (best.len == 0 or got > high) { best = one; high = got; } } return best; }
pub fn contOf(allo: std.mem.Allocator, cont: []const u8, publ: []const u8) ![]const u8 { const at = std.mem.indexOfScalar(u8, cont, ':') orelse return cont; const rest = std.mem.trim(u8, cont[at + 1 ..], " "); if (std.mem.indexOfAny(u8, rest, "0123456789") == null) return cont; return std.fmt.allocPrint(allo, "{s}: {s}", .{ mauz.LABE[std.hash.Wyhash.hash(1, publ) % mauz.LABE.len], rest }); }
pub fn labeled(allo: std.mem.Allocator, nich: cfgz.Nich, publ: []const u8) !cfgz.Nich { var outp = nich; if (nich.cont_pick) outp.cont_line = try contOf(allo, nich.cont_line, publ); return outp; }
pub fn apply(allo: std.mem.Allocator, nich: cfgz.Nich, tmplz: []const u8, vals: tmpl.Vals, text: []const u8) ![]const u8 { if (!nich.cont_pick) return text; const last = tmplz[if (std.mem.lastIndexOfScalar(u8, tmplz, '\n')) |at| at + 1 else 0..]; if (std.mem.indexOf(u8, last, "{cont}") == null or std.mem.indexOf(u8, last, "{code}") == null) return text; const cont = vals[tmpl.slotAt("cont").?]; const code = vals[tmpl.slotAt("code").?]; if (cont.len == 0 or code.len == 0) return text; const cut = if (std.mem.lastIndexOf(u8, text, CF.gapz)) |at| at + CF.gapz.len else 0; if (std.mem.indexOf(u8, text[cut..], code) == null) return text;
var line: []const u8 = mauOf(&mauz.LIST, code); for (CF.slot, [_][]const u8{ vals[tmpl.slotAt("pric").?], cont, code }) |slot, valu| line = try std.mem.replaceOwned(u8, allo, line, slot, valu); return std.mem.concat(allo, u8, &.{ text[0..cut], line }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
