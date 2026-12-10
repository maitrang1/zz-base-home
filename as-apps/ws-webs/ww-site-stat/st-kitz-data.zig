// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The shipped kit built into the exe
// Flo: get(rel): kit_dir set ? read <kit_dir>/<rel> : embedded table ; list(prefix): every kit file under a folder, sorted
// I/O: io, arena, kit_dir ("" = embedded), kit-relative path > ?bytes / []Entry
// ===================================================================
pub const std = @import("std");
pub const fa = @import("fs-file-atom.zig");
pub const Entry = struct { rel: []const u8, data: []const u8 };
pub fn e(comptime rel: []const u8) Entry {
return .{ .rel = rel, .data = @embedFile("kit/" ++ rel) };
}
pub const FILES = [_]Entry{
e("assets/lang-pick.js"),
e("assets/favicon.webp"),
e("assets/header.css"),
e("assets/logo.svg"),
e("assets/main.css"),
e("assets/main.js"),
e("components/audio.html"),
e("components/callout.html"),
e("components/details.html"),
e("components/figure.html"),
e("components/gallery.html"),
e("components/tab.html"),
e("components/tabs.html"),
e("components/video-file.html"),
e("components/video.html"),
e("i18n/en.json"),
e("i18n/geo-map.json"),
e("i18n/langs.json"),
e("partials/footer.html"),
e("partials/header.html"),
e("partials/head.html"),
e("prompts/translate-html.v1.txt"),
e("prompts/translate-md.v1.txt"),
e("prompts/translate-strings.v1.txt"),
e("starters/blank/source/404.md"),
e("starters/blank/source/home.md"),
e("starters/blank/source/i18n/en.json"),
e("starters/blank/source/redirects.json"),
e("templates/404.html"),
e("templates/home.html"),
e("templates/list.html"),
e("templates/page.html"),
e("templates/post.html"),
e("worker/_worker.js"),
e("workers/form-check/worker.js"),
};
pub const STARTERS = [_][]const u8{"blank"};
pub fn get(io: std.Io, a: std.mem.Allocator, kit_dir: []const u8, rel: []const u8) !?[]const u8 {
if (kit_dir.len > 0) {
const p = try fa.under(a, kit_dir, rel);
return fa.readOpt(io, a, p, 16 << 20);
}
for (FILES) |f| if (std.mem.eql(u8, f.rel, rel)) return f.data;
return null;
}
pub fn list(io: std.Io, a: std.mem.Allocator, kit_dir: []const u8, prefix: []const u8) ![]Entry {
var out: std.ArrayListUnmanaged(Entry) = .empty;
if (kit_dir.len > 0) {
const root = try fa.under(a, kit_dir, std.mem.trimEnd(u8, prefix, "/"));
for (try fa.list(io, a, root, &.{})) |it| {
const data = try fa.read(io, a, try fa.under(a, root, it.rel), 16 << 20);
try out.append(a, .{ .rel = it.rel, .data = data });
}
return out.toOwnedSlice(a);
}
for (FILES) |f| if (std.mem.startsWith(u8, f.rel, prefix)) try out.append(a, .{ .rel = f.rel[prefix.len..], .data = f.data });
std.mem.sort(Entry, out.items, {}, struct {
fn lt(_: void, x: Entry, y: Entry) bool {
return std.mem.lessThan(u8, x.rel, y.rel);
}
}.lt);
return out.toOwnedSlice(a);
}
pub fn isStarter(name: []const u8) bool {
for (STARTERS) |s| if (std.mem.eql(u8, s, name)) return true;
return false;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
