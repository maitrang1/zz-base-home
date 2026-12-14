// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build the Official Account article from text and image links
// Flo: first line = title > other lines = paragraphs > links = cover + images > JSON
// I/O: text + https links + author (caller) > article JSON, post id
// ===================================================================
const std = @import("std");
const CF = .{ .titl = 150, .desc = 300 };
const Blok = struct { type: []const u8, content: ?[]const u8 = null, url: ?[]const u8 = null };
pub const Arti = struct { title: []const u8, json: []const u8, paragraphs: usize, images: usize };
pub fn linkOk(url: []const u8) bool { return std.mem.startsWith(u8, url, "https://") and url.len > 12 and std.mem.findScalar(u8, url, ' ') == null; }
fn headOf(text: []const u8, maxz: usize) []const u8 { var iter = (std.unicode.Utf8View.init(text) catch return "").iterator(); var num: usize = 0; while (num < maxz) : (num += 1) { if (iter.nextCodepointSlice() == null) break; } return text[0..iter.i]; }
pub fn build(allo: std.mem.Allocator, text: []const u8, links: []const []const u8, author: []const u8, stat: []const u8) !Arti { if (links.len == 0) return error.BadLink; for (links) |url| { if (!linkOk(url)) return error.BadLink; }
var lines = std.mem.splitScalar(u8, text, '\n'); const title = std.mem.trim(u8, lines.next() orelse "", " \t\r"); if (title.len == 0 or headOf(title, CF.titl).len != title.len) return error.BadText;
var body: std.ArrayList(Blok) = .empty; var desc: []const u8 = ""; while (lines.next()) |raw| { const line = std.mem.trim(u8, raw, " \t\r"); if (line.len == 0) continue; if (desc.len == 0) desc = headOf(line, CF.desc); try body.append(allo, .{ .type = "text", .content = line }); }
const paras = body.items.len; if (paras == 0) try body.append(allo, .{ .type = "text", .content = title }); if (desc.len == 0) desc = title; for (links[1..]) |url| try body.append(allo, .{ .type = "image", .url = url });
const json = try std.json.Stringify.valueAlloc(allo, .{ .type = "normal", .title = title, .author = author, .cover = .{ .cover_type = "photo", .photo_url = links[0], .status = "show" }, .description = desc, .body = body.items, .status = stat, .comment = "show" }, .{ .emit_null_optional_fields = false });
return .{ .title = title, .json = json, .paragraphs = paras, .images = links.len }; }
pub fn postId(iden: []const u8, text: []const u8, links: []const []const u8) [16]u8 { var hsh = std.crypto.hash.sha2.Sha256.init(.{}); hsh.update("zaoa\x00"); hsh.update(iden); hsh.update("\x00"); hsh.update(text); for (links) |url| { hsh.update("\x00"); hsh.update(url); } var dig: [32]u8 = undefined; hsh.final(&dig); return std.fmt.bytesToHex(dig[0..8].*, .lower); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
