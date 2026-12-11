// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: GET /media?p=<path>: one photo from the media folder, read-only
// Flo: media folder set? > path guard > read with a size cap > send
// I/O: query + aa-conf-main.json media_dirz_* > photo bytes, 404 for all else
// ===================================================================
const std = @import("std"); const http = @import("http"); const stor = @import("store");
const CF = .{ .maxz = 10 * 1024 * 1024, .pmax = 512 };
const MIME = [_]struct { exte: []const u8, mime: []const u8 }{ .{ .exte = ".jpg", .mime = "image/jpeg" }, .{ .exte = ".jpeg", .mime = "image/jpeg" }, .{ .exte = ".png", .mime = "image/png" }, .{ .exte = ".webp", .mime = "image/webp" } };
pub fn mimeOf(path: []const u8) ?[]const u8 { for (MIME) |item| if (std.ascii.endsWithIgnoreCase(path, item.exte)) return item.mime; return null; }
// "/"-separated names of A-Z a-z 0-9 . _ - ; no name starts with "." so no "..", hidden file, drive, "\" or "%"
pub fn relOkay(path: []const u8) bool { if (path.len == 0 or path.len > CF.pmax or mimeOf(path) == null) return false; var segs = std.mem.splitScalar(u8, path, '/'); while (segs.next()) |seg| { if (seg.len == 0 or seg[0] == '.') return false; for (seg) |chr| if (!std.ascii.isAlphanumeric(chr) and chr != '.' and chr != '_' and chr != '-') return false; } return true; }
fn nonez(strm: *std.Io.net.Stream.Writer) !void { return http.respSend(strm, 404, "Not Found", "{\"error\":\"no_media\"}"); }
pub fn routMedia(allo: std.mem.Allocator, iozz: std.Io, strm: *std.Io.net.Stream.Writer, quer: []const u8) !void { const rela = http.querValu(quer, "p") orelse return nonez(strm); if (!relOkay(rela)) return nonez(strm); const base = (stor.mediaBase(allo) catch null) orelse return nonez(strm); const full = std.fs.path.join(allo, &.{ base, rela }) catch return nonez(strm); const data = std.Io.Dir.cwd().readFileAlloc(iozz, full, allo, .limited(CF.maxz)) catch return nonez(strm); return http.respRawzSend(strm, 200, "OK", mimeOf(rela).?, data); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
