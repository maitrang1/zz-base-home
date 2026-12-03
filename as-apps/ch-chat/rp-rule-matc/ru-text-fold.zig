// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fold text for matching: case, Vietnamese accents, words; phrase test, clean-up, hash
// Flo: UTF-8 walk > drop combining marks > map accents to ASCII > symbols and ASCII punctuation to one space > words
// I/O: raw text + allocator (caller) > folded words (arena owned), bool, hash hex
// ===================================================================
const std = @import("std");
const CF = .{ .digz = 6, .hide = "#" };
const Grup = struct { base: u8, chrs: []const u8 };
const GRPS = [_]Grup{ .{ .base = 'a', .chrs = "àáạảãâầấậẩẫăằắặẳẵÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴ" }, .{ .base = 'e', .chrs = "èéẹẻẽêềếệểễÈÉẸẺẼÊỀẾỆỂỄ" }, .{ .base = 'i', .chrs = "ìíịỉĩÌÍỊỈĨ" }, .{ .base = 'o', .chrs = "òóọỏõôồốộổỗơờớợởỡÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠ" }, .{ .base = 'u', .chrs = "ùúụủũưừứựửữÙÚỤỦŨƯỪỨỰỬỮ" }, .{ .base = 'y', .chrs = "ỳýỵỷỹỲÝỴỶỸ" }, .{ .base = 'd', .chrs = "đĐ" } };
fn baseOf(cpzz: u21) ?u8 { inline for (GRPS) |grp| { const view = comptime std.unicode.Utf8View.initComptime(grp.chrs); var iter = view.iterator(); while (iter.nextCodepoint()) |one| { if (one == cpzz) return grp.base; } } return null; }
fn markzOkay(cpzz: u21) bool { return cpzz >= 0x300 and cpzz <= 0x36F; }
fn symbOkay(cpzz: u21) bool { return (cpzz >= 0x80 and cpzz <= 0xBF) or cpzz == 0xD7 or cpzz == 0xF7 or (cpzz >= 0x2000 and cpzz <= 0x206F) or (cpzz >= 0x2190 and cpzz <= 0x2BFF) or (cpzz >= 0x3000 and cpzz <= 0x303F) or (cpzz >= 0xFE00 and cpzz <= 0xFE0F) or (cpzz >= 0xFF00 and cpzz <= 0xFF0F) or (cpzz >= 0x1F000 and cpzz <= 0x1FAFF); }
pub fn cutz(text: []const u8, maxz: usize) []const u8 { if (text.len <= maxz) return text; var endz = maxz; while (endz > 0 and (text[endz] & 0xC0) == 0x80) endz -= 1; return text[0..endz]; }
pub fn fold(allo: std.mem.Allocator, text: []const u8) ![]u8 { const view = std.unicode.Utf8View.init(text) catch return error.BadMsgz; var iter = view.iterator(); var outp: std.ArrayList(u8) = .empty; var gapz = false; while (iter.nextCodepoint()) |cpzz| { if (markzOkay(cpzz)) continue; var one: [4]u8 = undefined; var lenz: usize = 0; if (cpzz < 0x80) { const low = std.ascii.toLower(@intCast(cpzz)); if (std.ascii.isAlphanumeric(low)) { one[0] = low; lenz = 1; } } else if (baseOf(cpzz)) |base| { one[0] = base; lenz = 1; } else if (!symbOkay(cpzz)) { lenz = std.unicode.utf8Encode(cpzz, &one) catch 0; }
if (lenz == 0) { gapz = true; continue; } if (gapz and outp.items.len > 0) try outp.append(allo, ' '); gapz = false; try outp.appendSlice(allo, one[0..lenz]); } return outp.items; }
pub fn hasPhrase(hayz: []const u8, need: []const u8) bool { if (need.len == 0 or need.len > hayz.len) return false; var posz: usize = 0; while (std.mem.indexOfPos(u8, hayz, posz, need)) |atzz| { const befo = atzz == 0 or hayz[atzz - 1] == ' '; const endz = atzz + need.len; const afte = endz == hayz.len or hayz[endz] == ' '; if (befo and afte) return true; posz = atzz + 1; } return false; }
pub fn wordCnt(text: []const u8) usize { if (text.len == 0) return 0; return std.mem.count(u8, text, " ") + 1; }
fn digzCnt(word: []const u8) usize { var cntz: usize = 0; for (word) |chrz| { if (std.ascii.isDigit(chrz)) cntz += 1; } return cntz; }
pub fn clean(allo: std.mem.Allocator, folded: []const u8, maxz: usize) ![]u8 { var outp: std.ArrayList(u8) = .empty; var iter = std.mem.tokenizeScalar(u8, folded, ' '); while (iter.next()) |word| { const part = if (digzCnt(word) >= CF.digz) CF.hide else word; if (outp.items.len == 0 and part.len > maxz) { try outp.appendSlice(allo, cutz(part, maxz)); break; } const need = part.len + @as(usize, if (outp.items.len > 0) 1 else 0); if (outp.items.len + need > maxz) break; if (outp.items.len > 0) try outp.append(allo, ' '); try outp.appendSlice(allo, part); } return outp.items; }
pub fn hashHex(allo: std.mem.Allocator, parts: []const []const u8) ![]u8 { var hshr = std.crypto.hash.sha2.Sha256.init(.{}); for (parts) |part| { var lenb: [8]u8 = undefined; std.mem.writeInt(u64, &lenb, part.len, .little); hshr.update(&lenb); hshr.update(part); } var outz: [32]u8 = undefined; hshr.final(&outz); return std.fmt.allocPrint(allo, "{x}", .{outz[0..16]}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
