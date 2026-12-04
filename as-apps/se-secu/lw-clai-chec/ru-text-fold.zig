// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fold text for claim matching: case, Vietnamese accents, words; whole-phrase positions
// Flo: UTF-8 walk > drop combining marks > map accents to ASCII > keep a-z 0-9 % # > other symbols and punctuation to one space > find phrase on word edges
// I/O: raw text + allocator (caller) > folded text (arena owned); folded text + phrase > byte offsets
// ===================================================================
const std = @import("std");
const Grup = struct { base: u8, chrs: []const u8 };
const GRPS = [_]Grup{ .{ .base = 'a', .chrs = "àáạảãâầấậẩẫăằắặẳẵÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴ" }, .{ .base = 'e', .chrs = "èéẹẻẽêềếệểễÈÉẸẺẼÊỀẾỆỂỄ" }, .{ .base = 'i', .chrs = "ìíịỉĩÌÍỊỈĨ" }, .{ .base = 'o', .chrs = "òóọỏõôồốộổỗơờớợởỡÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠ" }, .{ .base = 'u', .chrs = "ùúụủũưừứựửữÙÚỤỦŨƯỪỨỰỬỮ" }, .{ .base = 'y', .chrs = "ỳýỵỷỹỲÝỴỶỸ" }, .{ .base = 'd', .chrs = "đĐ" } };
fn baseOf(cpzz: u21) ?u8 { inline for (GRPS) |grp| { const view = comptime std.unicode.Utf8View.initComptime(grp.chrs); var iter = view.iterator(); while (iter.nextCodepoint()) |one| { if (one == cpzz) return grp.base; } } return null; }
fn markzOkay(cpzz: u21) bool { return cpzz >= 0x300 and cpzz <= 0x36F; }
fn symbOkay(cpzz: u21) bool { return (cpzz >= 0x80 and cpzz <= 0xBF) or cpzz == 0xD7 or cpzz == 0xF7 or (cpzz >= 0x2000 and cpzz <= 0x206F) or (cpzz >= 0x2190 and cpzz <= 0x2BFF) or (cpzz >= 0x3000 and cpzz <= 0x303F) or (cpzz >= 0xFE00 and cpzz <= 0xFE0F) or (cpzz >= 0xFF00 and cpzz <= 0xFF0F) or (cpzz >= 0x1F000 and cpzz <= 0x1FAFF); }
pub fn wordChar(chrz: u8) bool { return std.ascii.isAlphanumeric(chrz) or chrz == '%' or chrz == '#'; }
pub fn fold(allo: std.mem.Allocator, text: []const u8) ![]u8 { const view = std.unicode.Utf8View.init(text) catch return error.BadText; var iter = view.iterator(); var outp: std.ArrayList(u8) = .empty; var gapz = false; while (iter.nextCodepoint()) |cpzz| { if (markzOkay(cpzz)) continue; var one: [4]u8 = undefined; var lenz: usize = 0; if (cpzz < 0x80) { const low = std.ascii.toLower(@intCast(cpzz)); if (wordChar(low)) { one[0] = low; lenz = 1; } } else if (baseOf(cpzz)) |base| { one[0] = base; lenz = 1; } else if (!symbOkay(cpzz)) { lenz = std.unicode.utf8Encode(cpzz, &one) catch 0; }
if (lenz == 0) { gapz = true; continue; } if (gapz and outp.items.len > 0) try outp.append(allo, ' '); gapz = false; try outp.appendSlice(allo, one[0..lenz]); } return outp.items; }
pub fn phrasePosi(allo: std.mem.Allocator, hayz: []const u8, need: []const u8) ![]usize { var outp: std.ArrayList(usize) = .empty; if (need.len == 0 or need.len > hayz.len) return outp.items; var posz: usize = 0; while (std.mem.indexOfPos(u8, hayz, posz, need)) |atzz| { const befo = atzz == 0 or hayz[atzz - 1] == ' '; const endz = atzz + need.len; const afte = endz == hayz.len or hayz[endz] == ' '; if (befo and afte) try outp.append(allo, atzz); posz = atzz + 1; } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
