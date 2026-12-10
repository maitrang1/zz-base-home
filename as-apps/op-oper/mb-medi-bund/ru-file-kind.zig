// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: What a downloaded file is, from its first bytes (never from the link): extension + MIME, or a refusal (HTML page, empty)
// Flo: first bytes > magic table (images, video, audio, docs, archives) > HTML or text sniff = refuse > unknown binary = bin
// I/O: first bytes of the file + Content-Type header (caller) > Kind; pure
// ===================================================================
const std = @import("std");
pub const Kind = struct { extz: []const u8, mime: []const u8 };
pub const Sniff = union(enum) { okay: Kind, html, empt };
const Magi = struct { at: usize, sig: []const u8, kind: Kind };
const MAGI = [_]Magi{ .{ .at = 0, .sig = "\xFF\xD8\xFF", .kind = .{ .extz = "jpg", .mime = "image/jpeg" } }, .{ .at = 0, .sig = "\x89PNG\r\n\x1A\n", .kind = .{ .extz = "png", .mime = "image/png" } }, .{ .at = 0, .sig = "GIF8", .kind = .{ .extz = "gif", .mime = "image/gif" } }, .{ .at = 0, .sig = "\xFF\x0A", .kind = .{ .extz = "jxl", .mime = "image/jxl" } }, .{ .at = 0, .sig = "\x00\x00\x00\x0CJXL \x0D\x0A\x87\x0A", .kind = .{ .extz = "jxl", .mime = "image/jxl" } }, .{ .at = 0, .sig = "BM", .kind = .{ .extz = "bmp", .mime = "image/bmp" } },
.{ .at = 0, .sig = "%PDF", .kind = .{ .extz = "pdf", .mime = "application/pdf" } }, .{ .at = 0, .sig = "PK\x03\x04", .kind = .{ .extz = "zip", .mime = "application/zip" } }, .{ .at = 0, .sig = "\x1A\x45\xDF\xA3", .kind = .{ .extz = "webm", .mime = "video/webm" } }, .{ .at = 0, .sig = "ID3", .kind = .{ .extz = "mp3", .mime = "audio/mpeg" } }, .{ .at = 0, .sig = "OggS", .kind = .{ .extz = "ogg", .mime = "audio/ogg" } }, .{ .at = 0, .sig = "#!AMR", .kind = .{ .extz = "amr", .mime = "audio/amr" } } };
const FTYP = [_]struct { brnd: []const u8, kind: Kind }{ .{ .brnd = "heic", .kind = .{ .extz = "heic", .mime = "image/heic" } }, .{ .brnd = "heix", .kind = .{ .extz = "heic", .mime = "image/heic" } }, .{ .brnd = "mif1", .kind = .{ .extz = "heic", .mime = "image/heif" } }, .{ .brnd = "avif", .kind = .{ .extz = "avif", .mime = "image/avif" } }, .{ .brnd = "qt  ", .kind = .{ .extz = "mov", .mime = "video/quicktime" } }, .{ .brnd = "M4A ", .kind = .{ .extz = "m4a", .mime = "audio/mp4" } } };
const MP4Z: Kind = .{ .extz = "mp4", .mime = "video/mp4" };
const BINZ: Kind = .{ .extz = "bin", .mime = "application/octet-stream" };
fn riff(head: []const u8) ?Kind { if (head.len < 12 or !std.mem.eql(u8, head[0..4], "RIFF")) return null; if (std.mem.eql(u8, head[8..12], "WEBP")) return .{ .extz = "webp", .mime = "image/webp" }; if (std.mem.eql(u8, head[8..12], "AVI ")) return .{ .extz = "avi", .mime = "video/x-msvideo" }; if (std.mem.eql(u8, head[8..12], "WAVE")) return .{ .extz = "wav", .mime = "audio/wav" }; return null; }
fn ftyp(head: []const u8) ?Kind { if (head.len < 12 or !std.mem.eql(u8, head[4..8], "ftyp")) return null; for (FTYP) |one| { if (std.mem.eql(u8, head[8..12], one.brnd)) return one.kind; } return MP4Z; }
// a body that starts like markup (after spaces / BOM) is a web page, never media: a login wall or an error page
fn htmlLike(head: []const u8) bool { var rest = head; if (std.mem.startsWith(u8, rest, "\xEF\xBB\xBF")) rest = rest[3..]; rest = std.mem.trimStart(u8, rest, " \t\r\n"); if (rest.len == 0 or rest[0] != '<') return false; return true; }
pub fn sniff(head: []const u8, ctyp: []const u8) Sniff { if (head.len == 0) return .empt; for (MAGI) |one| { if (head.len >= one.at + one.sig.len and std.mem.eql(u8, head[one.at .. one.at + one.sig.len], one.sig)) return .{ .okay = one.kind }; } if (riff(head)) |knd| return .{ .okay = knd }; if (ftyp(head)) |knd| return .{ .okay = knd };
if (htmlLike(head) or std.ascii.startsWithIgnoreCase(ctyp, "text/") or std.ascii.startsWithIgnoreCase(ctyp, "application/json")) return .html; return .{ .okay = BINZ }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
