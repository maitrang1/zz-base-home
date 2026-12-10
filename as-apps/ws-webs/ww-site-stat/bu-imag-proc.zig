// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read image sizes, make WebP or AVIF variants
// Flo: <img src> local ? size from file : skip > variants (cache by content hash, cwebp or ffmpeg) > srcset + sizes (picture for 2 formats) > hero: fetchpriority + preload link ; others: loading=lazy
// I/O: Bld, page HTML, hero image URL ("" = first image) > HTML with rewritten img tags + one preload <link> for the head
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const ha = @import("pa-html-attr.zig");
pub const fa = @import("fs-file-atom.zig");
pub const er = @import("pc-exec-runz.zig");
pub const he = @import("ec-html-esca.zig");
pub const CF = .{ .head_max = @as(usize, 512 << 10), .sizes = "(max-width: 760px) 100vw, 760px", .q_webp = "80", .q_avif = "60", .enc_timeout_s = @as(u32, 120) };
pub const Dim = struct { w: u32, h: u32 };
pub fn be16(b: []const u8) u32 {
return (@as(u32, b[0]) << 8) | b[1];
}
pub fn be32(b: []const u8) u32 {
return (@as(u32, b[0]) << 24) | (@as(u32, b[1]) << 16) | (@as(u32, b[2]) << 8) | b[3];
}
pub fn le16(b: []const u8) u32 {
return (@as(u32, b[1]) << 8) | b[0];
}
pub fn le24(b: []const u8) u32 {
return (@as(u32, b[2]) << 16) | (@as(u32, b[1]) << 8) | b[0];
}
pub fn dims(h: []const u8) ?Dim {
if (h.len >= 24 and std.mem.eql(u8, h[0..8], "\x89PNG\r\n\x1a\n")) return .{ .w = be32(h[16..20]), .h = be32(h[20..24]) };
if (h.len >= 10 and (std.mem.startsWith(u8, h, "GIF87a") or std.mem.startsWith(u8, h, "GIF89a"))) return .{ .w = le16(h[6..8]), .h = le16(h[8..10]) };
if (h.len >= 30 and std.mem.eql(u8, h[0..4], "RIFF") and std.mem.eql(u8, h[8..12], "WEBP")) {
const kind = h[12..16];
if (std.mem.eql(u8, kind, "VP8 ")) return .{ .w = le16(h[26..28]) & 0x3fff, .h = le16(h[28..30]) & 0x3fff };
if (std.mem.eql(u8, kind, "VP8L") and h.len >= 25) {
const bits = @as(u32, h[21]) | (@as(u32, h[22]) << 8) | (@as(u32, h[23]) << 16) | (@as(u32, h[24]) << 24);
return .{ .w = (bits & 0x3fff) + 1, .h = ((bits >> 14) & 0x3fff) + 1 };
}
if (std.mem.eql(u8, kind, "VP8X")) return .{ .w = le24(h[24..27]) + 1, .h = le24(h[27..30]) + 1 };
return null;
}
if (h.len >= 4 and h[0] == 0xff and h[1] == 0xd8) {
var i: usize = 2;
while (i + 9 < h.len) {
if (h[i] != 0xff) return null;
const m = h[i + 1];
if (m == 0xff) {
i += 1;
continue;
}
const len = be16(h[i + 2 .. i + 4]);
const sof = (m >= 0xc0 and m <= 0xcf) and m != 0xc4 and m != 0xc8 and m != 0xcc;
if (sof) return .{ .w = be16(h[i + 7 .. i + 9]), .h = be16(h[i + 5 .. i + 7]) };
if (m == 0xd9 or m == 0xda) return null;
i += 2 + len;
}
}
return null;
}
pub const Enc = enum { none, cwebp, ffmpeg };
pub const Media = struct {
b: *bc.Bld,
webp: Enc = .none,
avif: bool = false,
probed: bool = false,
warned: bool = false,
dims_cache: std.StringHashMapUnmanaged(?Dim) = .empty,
fn probe(m: *Media) void {
if (m.probed) return;
m.probed = true;
const b = m.b;
const mode = b.site.media.encoder;
if (std.mem.eql(u8, mode, "none") or b.ignored("media")) return;
const want_webp = has(b.site.media.formats, "webp");
const want_avif = has(b.site.media.formats, "avif");
const try_cw = !std.mem.eql(u8, mode, "ffmpeg");
const try_ff = !std.mem.eql(u8, mode, "cwebp");
if (want_webp and try_cw and runs(b, &.{ b.cfg.encoder_paths.cwebp, "-version" })) m.webp = .cwebp;
const ff_ok = try_ff and runs(b, &.{ b.cfg.encoder_paths.ffmpeg, "-version" });
if (want_webp and m.webp == .none and ff_ok) m.webp = .ffmpeg;
m.avif = want_avif and ff_ok;
if (m.webp == .none and !m.avif and !m.warned) {
m.warned = true;
b.warn("no image encoder found (cwebp or ffmpeg): original images ship, no smaller copies", .{});
}
}
fn dimOf(m: *Media, src: []const u8) ?Dim {
if (m.dims_cache.get(src)) |d| return d;
const head = blk: {
const f = std.Io.Dir.cwd().openFile(m.b.io, src, .{}) catch break :blk null;
defer f.close(m.b.io);
const buf = m.b.a.alloc(u8, CF.head_max) catch break :blk null;
var n: usize = 0;
while (n < buf.len) {
const k = f.readStreaming(m.b.io, &.{buf[n..]}) catch break;
if (k == 0) break;
n += k;
}
break :blk buf[0..n];
};
const d: ?Dim = if (head) |h| dims(h) else null;
m.dims_cache.put(m.b.a, src, d) catch {};
return d;
}
fn variant(m: *Media, src: []const u8, src_hash: []const u8, w: u32, fmt: []const u8) ?[]const u8 {
const b = m.b;
const name = std.fmt.allocPrint(b.a, "{s}-{d}.{s}", .{ src_hash, w, fmt }) catch return null;
const dst = std.fs.path.join(b.a, &.{ b.cache_dir, "media", name }) catch return null;
if (fa.exists(b.io, dst) and !b.always("media")) return dst;
if (b.dry) return null;
fa.mkdirs(b.io, std.fs.path.dirname(dst).?) catch return null;
const part = std.mem.concat(b.a, u8, &.{ dst, ".part.", fmt }) catch return null;
var wb: [16]u8 = undefined;
const ws = std.fmt.bufPrint(&wb, "{d}", .{w}) catch return null;
const scale = std.fmt.allocPrint(b.a, "scale={d}:-2", .{w}) catch return null;
const is_webp = std.mem.eql(u8, fmt, "webp");
const cwebp = b.cfg.encoder_paths.cwebp;
const a_cw = [_][]const u8{ cwebp, "-quiet", "-q", CF.q_webp, "-resize", ws, "0", src, "-o", part };
const a_fw = [_][]const u8{ b.cfg.encoder_paths.ffmpeg, "-y", "-loglevel", "error", "-i", src, "-vf", scale, "-quality", CF.q_webp, part };
const a_fa = [_][]const u8{ b.cfg.encoder_paths.ffmpeg, "-y", "-loglevel", "error", "-i", src, "-vf", scale, "-crf", "32", "-b:v", "0", part };
const argv: []const []const u8 = if (is_webp and m.webp == .cwebp) &a_cw else if (is_webp) &a_fw else &a_fa;
const r = er.run(b.io, b.a, argv, CF.enc_timeout_s, null, "");
if (!r.started or r.code != 0 or !fa.exists(b.io, part)) {
b.warn("image encode failed for {s} ({s} {d}w): {s}", .{ std.fs.path.basename(src), fmt, w, std.mem.trim(u8, r.err, " \r\n") });
return null;
}
std.Io.Dir.rename(std.Io.Dir.cwd(), part, std.Io.Dir.cwd(), dst, b.io) catch return null;
return dst;
}
};
pub fn has(list: []const []const u8, v: []const u8) bool {
for (list) |x| if (std.mem.eql(u8, x, v)) return true;
return false;
}
pub fn runs(b: *bc.Bld, argv: []const []const u8) bool {
const r = er.run(b.io, b.a, argv, 10, null, "");
return r.started and r.code == 0;
}
pub fn raster(rel: []const u8) bool {
const exts = [_][]const u8{ ".jpg", ".jpeg", ".png" };
for (exts) |e| if (std.ascii.endsWithIgnoreCase(rel, e)) return true;
return false;
}
pub const Ctx = struct { m: *Media, hero: []const u8, hero_done: bool = false, preload: []const u8 = "" };
pub fn relOf(b: *bc.Bld, url: []const u8) ?[]const u8 {
var u = url;
if (b.base.len > 0) {
if (!std.mem.startsWith(u8, u, b.base)) return null;
u = u[b.base.len..];
}
if (u.len < 2 or u[0] != '/' or u[1] == '/') return null;
const q = std.mem.indexOfAny(u8, u, "?#") orelse u.len;
return u[1..q];
}
pub fn imgTag(ctx: *anyopaque, a: std.mem.Allocator, t: ha.Tag) anyerror!?[]const u8 {
if (!std.ascii.eqlIgnoreCase(t.name, "img")) return null;
const c: *Ctx = @ptrCast(@alignCast(ctx));
const m = c.m;
const b = m.b;
const src = ha.get(t, "src") orelse return null;
var attrs: std.ArrayListUnmanaged(ha.Attr) = .empty;
try attrs.appendSlice(a, t.attrs);
const is_hero = !c.hero_done and (c.hero.len == 0 or std.mem.eql(u8, c.hero, src));
if (is_hero) c.hero_done = true;
var srcset: []const u8 = "";
var avifset: []const u8 = "";
if (relOf(b, src)) |rel| if (b.outs.get(rel)) |fp| if ((fp.class == .media or fp.class == .asset) and fp.src.len > 0) {
const f = fp.*;
if (m.dimOf(f.src)) |d| {
if (ha.get(t, "width") == null and ha.get(t, "height") == null) {
try attrs.append(a, .{ .name = "width", .value = try std.fmt.allocPrint(a, "{d}", .{d.w}), .quoted = true });
try attrs.append(a, .{ .name = "height", .value = try std.fmt.allocPrint(a, "{d}", .{d.h}), .quoted = true });
}
if (raster(rel) and ha.get(t, "srcset") == null) {
m.probe();
if (m.webp != .none or m.avif) {
const h = try fa.sha256File(b.io, f.src, @as(u64, b.cfg.max_file_mib) << 20);
const hs = try a.dupe(u8, h[0..16]);
var sw: std.ArrayListUnmanaged(u8) = .empty;
var sa: std.ArrayListUnmanaged(u8) = .empty;
const ext = std.fs.path.extension(rel);
const stem = rel[0 .. rel.len - ext.len];
for (b.site.media.widths) |w| {
if (w >= d.w) continue;
inline for (.{ "webp", "avif" }) |fmt| {
const on = if (comptime std.mem.eql(u8, fmt, "webp")) m.webp != .none else m.avif;
if (on) if (m.variant(f.src, hs, w, fmt)) |cache_path| {
const vrel = try std.fmt.allocPrint(a, "{s}-{d}.{s}", .{ stem, w, fmt });
if (!b.outs.has(vrel)) try b.outs.addCopy(vrel, cache_path, fa.size(b.io, cache_path) orelse 0, "media", .media, f.from);
const list = if (comptime std.mem.eql(u8, fmt, "webp")) &sw else &sa;
if (list.items.len > 0) try list.appendSlice(a, ", ");
try list.print(a, "{s} {d}w", .{ b.path(try std.mem.concat(a, u8, &.{ "/", vrel })), w });
};
}
}
if (sw.items.len > 0) {
try sw.print(a, ", {s} {d}w", .{ src, d.w });
srcset = sw.items;
}
if (sa.items.len > 0) {
try sa.print(a, ", {s} {d}w", .{ src, d.w });
avifset = sa.items;
}
}
}
}
};
if (srcset.len > 0) {
try attrs.append(a, .{ .name = "srcset", .value = srcset, .quoted = true });
try attrs.append(a, .{ .name = "sizes", .value = CF.sizes, .quoted = true });
}
if (ha.get(t, "decoding") == null) try attrs.append(a, .{ .name = "decoding", .value = "async", .quoted = true });
if (is_hero) {
if (ha.get(t, "fetchpriority") == null) try attrs.append(a, .{ .name = "fetchpriority", .value = "high", .quoted = true });
var pl: std.ArrayListUnmanaged(u8) = .empty;
try pl.appendSlice(a, "<link rel=\"preload\" as=\"image\" href=\"");
try pl.appendSlice(a, src);
try pl.appendSlice(a, "\"");
if (srcset.len > 0) try pl.print(a, " imagesrcset=\"{s}\" imagesizes=\"{s}\"", .{ srcset, CF.sizes });
try pl.appendSlice(a, " fetchpriority=\"high\">");
c.preload = pl.items;
} else if (ha.get(t, "loading") == null) try attrs.append(a, .{ .name = "loading", .value = "lazy", .quoted = true });
const tag = try ha.build(a, t.name, attrs.items, false);
if (avifset.len == 0) return tag;
return try std.mem.concat(a, u8, &.{ "<picture><source type=\"image/avif\" srcset=\"", avifset, "\" sizes=\"", CF.sizes, "\">", tag, "</picture>" });
}
pub const Done = struct { html: []const u8, preload: []const u8 };
pub fn rewrite(m: *Media, html: []const u8, hero: []const u8, taken: bool) !Done {
var c = Ctx{ .m = m, .hero = hero, .hero_done = taken };
const out = try ha.eachTag(m.b.a, html, &c, imgTag);
return .{ .html = out, .preload = c.preload };
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
