// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: scrb rules: the seller's own text with every trace of the seller cut out (contact and address lines, the seller's name, phones, links, plates, chassis numbers)
// Flo: drop lines that name a contact or an address > cut the exact seller name > phones, links, plates, VINs (ru-copy-priv) > close double spaces, trim blank lines
// I/O: text + seller name (caller) > text (arena owned); pure, no disk, no clock; held() = a long digit run is still there
// ===================================================================
const std = @import("std"); const priv = @import("ru-copy-priv.zig");
const CF = .{ .namez = 3, .digz = 9, .parz = 3 };
pub const VERS = "3";
const LINE = [_][]const u8{ "đ/c", "Đ/c", "Đ/C", "đ/chỉ", "Đ/chỉ", "đc:", "Đc:", "ĐC:", "địa chỉ", "Địa chỉ", "ĐỊA CHỈ", "dia chi", "số nhà", "Số nhà", "SỐ NHÀ", "ngõ ", "Ngõ ", "NGÕ ", "ngách", "Ngách", "phường", "Phường", "PHƯỜNG", "quận", "Quận", "QUẬN", "huyện", "Huyện", "HUYỆN", "liên hệ", "Liên hệ", "LIÊN HỆ", "lien he", "lh:", "lh ", "hotline", "zalo", "sđt", "Sđt", "SĐT", "sdt", "fb:", "facebook", "gọi ", "Gọi ", "GỌI ", "call ", "inbox", "Inbox", "INBOX", "bks", "biển số", "Biển số", "BIỂN SỐ", "bien so" };
const LIST = [_][]const u8{ "sell_phon", "list_link", "plat_", "vinz_" };
fn lowFind(line: []const u8, key: []const u8) bool { if (key.len > line.len) return false; var at: usize = 0; while (at + key.len <= line.len) : (at += 1) { if (std.ascii.eqlIgnoreCase(line[at .. at + key.len], key)) return true; } return false; }
fn contact(line: []const u8) bool { for (LINE) |key| { if (lowFind(line, key)) return true; } return false; }
fn noName(allo: std.mem.Allocator, name: []const u8, text: []const u8) ![]const u8 { const want = std.mem.trim(u8, name, " \r\n\t"); if (want.len < CF.namez) return text; var outp: std.ArrayList(u8) = .empty; var at: usize = 0; while (at < text.len) { if (at + want.len <= text.len and std.ascii.eqlIgnoreCase(text[at .. at + want.len], want)) { at += want.len; continue; } try outp.append(allo, text[at]); at += 1; } return outp.items; }
fn dropLines(allo: std.mem.Allocator, text: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; var lines = std.mem.splitScalar(u8, text, '\n'); var blank = false; var frst = true; while (lines.next()) |raw| { const line = std.mem.trim(u8, raw, " \r\t"); if (line.len > 0 and contact(line)) continue; if (line.len == 0) { if (blank or frst) continue; blank = true; } else blank = false; if (!frst) try outp.append(allo, '\n'); frst = false; for (line) |chr| { if (chr == ' ' and outp.items.len > 0 and outp.items[outp.items.len - 1] == ' ') continue; try outp.append(allo, chr); } } return std.mem.trim(u8, outp.items, " \r\n\t"); }
// the text without the seller: contact and address lines, the exact name, phones, links, plates, chassis numbers
pub fn scrub(allo: std.mem.Allocator, name: []const u8, text: []const u8) ![]const u8 { const body = try dropLines(allo, text); const named = try noName(allo, name, body); const clean = try priv.scrub(allo, &LIST, "", named); return capParas(try dropLines(allo, clean)); }
fn capParas(text: []const u8) []const u8 { var at: usize = 0; var seen: usize = 1; while (std.mem.indexOfPos(u8, text, at, "\n\n")) |hit| { if (seen == CF.parz) return std.mem.trim(u8, text[0..hit], " \r\n\t"); seen += 1; at = hit + 2; } return text; }
// still a run of 9 or more digits (a phone with no 0 up front, a plain number): never post it
pub fn held(text: []const u8) bool { var cntz: usize = 0; for (text) |chr| { if (std.ascii.isDigit(chr)) { cntz += 1; if (cntz >= CF.digz) return true; } else cntz = 0; } return false; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
