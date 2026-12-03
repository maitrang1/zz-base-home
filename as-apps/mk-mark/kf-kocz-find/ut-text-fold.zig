// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fold text to plain lowercase words for matching
// Flo: decode UTF-8 > Vietnamese letters to ASCII base > drop combining marks > other symbols to one space > pad with spaces
// I/O: any text (caller) > " word word " ASCII text (caller allocator); hasWord checks a padded phrase
// ===================================================================
const std = @import("std");
const Grup = struct { bas: u8, lett: []const u8 };
const GRP = [_]Grup{ .{ .bas = 'a', .lett = "àáảãạăằắẳẵặâầấẩẫậÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬ" }, .{ .bas = 'e', .lett = "èéẻẽẹêềếểễệÈÉẺẼẸÊỀẾỂỄỆ" }, .{ .bas = 'i', .lett = "ìíỉĩịÌÍỈĨỊ" }, .{ .bas = 'o', .lett = "òóỏõọôồốổỗộơờớởỡợÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢ" }, .{ .bas = 'u', .lett = "ùúủũụưừứửữựÙÚỦŨỤƯỪỨỬỮỰ" }, .{ .bas = 'y', .lett = "ỳýỷỹỵỲÝỶỸỴ" }, .{ .bas = 'd', .lett = "đĐ" } };
const Entz = struct { cpzz: u21, bas: u8 };
fn cntz() usize { @setEvalBranchQuota(200000); var numb: usize = 0; for (GRP) |grp| { var vwzz = std.unicode.Utf8View.initComptime(grp.lett); var iter = vwzz.iterator(); while (iter.nextCodepoint()) |_| numb += 1; } return numb; }
const TBL = blk: { @setEvalBranchQuota(200000); var tblz: [cntz()]Entz = undefined; var indx: usize = 0; for (GRP) |grp| { var vwzz = std.unicode.Utf8View.initComptime(grp.lett); var iter = vwzz.iterator(); while (iter.nextCodepoint()) |cpzz| { tblz[indx] = .{ .cpzz = cpzz, .bas = grp.bas }; indx += 1; } } break :blk tblz; };
fn baseOf(cpzz: u21) u8 { for (TBL) |entz| { if (entz.cpzz == cpzz) return entz.bas; } return 0; }
fn putz(allo: std.mem.Allocator, outp: *std.ArrayList(u8), byte: u8) !void { if (byte == ' ') { if (outp.items.len > 0 and outp.items[outp.items.len - 1] == ' ') return; } try outp.append(allo, byte); }
pub fn fold(allo: std.mem.Allocator, text: []const u8) ![]u8 { var outp: std.ArrayList(u8) = .empty; errdefer outp.deinit(allo); try outp.append(allo, ' '); var indx: usize = 0;
while (indx < text.len) { const lenz = std.unicode.utf8ByteSequenceLength(text[indx]) catch { try putz(allo, &outp, ' '); indx += 1; continue; }; if (indx + lenz > text.len) { try putz(allo, &outp, ' '); indx += 1; continue; } const cpzz = std.unicode.utf8Decode(text[indx .. indx + lenz]) catch { try putz(allo, &outp, ' '); indx += 1; continue; }; indx += lenz;
if (cpzz < 128) { const chrz: u8 = @intCast(cpzz); if (std.ascii.isAlphanumeric(chrz)) { try putz(allo, &outp, std.ascii.toLower(chrz)); } else try putz(allo, &outp, ' '); continue; } if (cpzz >= 0x300 and cpzz <= 0x36F) continue; const base = baseOf(cpzz); try putz(allo, &outp, if (base != 0) base else ' '); }
try putz(allo, &outp, ' '); return outp.toOwnedSlice(allo); }
pub fn hasWord(hayz: []const u8, phrz: []const u8) bool { if (phrz.len < 3) return false; return std.mem.find(u8, hayz, phrz) != null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
