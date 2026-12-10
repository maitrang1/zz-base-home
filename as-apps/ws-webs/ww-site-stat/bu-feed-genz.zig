// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Write one Atom feed per language
// Flo: per lang: posts of that lang (newest first, capped) > feed head (self link, updated = newest entry) > entries (escaped) > output
// I/O: Bld, posts > outputs feed.xml per language
// ===================================================================
const std = @import("std");
const bc = @import("bu-buil-ctxz.zig");
const pb = @import("bu-post-buil.zig");
const he = @import("ec-html-esca.zig");
const clk = @import("ti-cloc-util.zig");
const CF = .{ .entries = @as(usize, 20) };
fn rfc(a: std.mem.Allocator, s: i64) ![]const u8 {
var b: [20]u8 = undefined;
return a.dupe(u8, clk.rfc3339(&b, s));
}
pub fn run(b: *bc.Bld, posts: []const pb.Post) !void {
const a = b.a;
for (b.i18n.langs) |lang| {
const pre = b.i18n.prefix(lang);
const list = try pb.ofLang(a, posts, lang);
const take = list[0..@min(list.len, CF.entries)];
var newest: i64 = 0;
for (take) |p| newest = @max(newest, @max(p.upd_s, p.date_s));
const self = b.abs(try std.mem.concat(a, u8, &.{ pre, "/feed.xml" }));
const home = b.abs(try std.mem.concat(a, u8, &.{ pre, "/" }));
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.appendSlice(a, "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<feed xmlns=\"http://www.w3.org/2005/Atom\" xml:lang=\"");
try out.appendSlice(a, lang);
try out.appendSlice(a, "\">\n<title>");
try he.put(a, &out, b.site.domain.brand);
try out.appendSlice(a, "</title>\n<link rel=\"self\" href=\"");
try he.put(a, &out, self);
try out.appendSlice(a, "\"/>\n<link href=\"");
try he.put(a, &out, home);
try out.appendSlice(a, "\"/>\n<id>");
try he.put(a, &out, home);
try out.appendSlice(a, "</id>\n<updated>");
try out.appendSlice(a, try rfc(a, newest));
try out.appendSlice(a, "</updated>\n<author><name>");
try he.put(a, &out, b.site.domain.brand);
try out.appendSlice(a, "</name></author>\n");
for (take) |p| {
const url = b.abs(p.path);
try out.appendSlice(a, "<entry><title>");
try he.put(a, &out, p.front.title);
try out.appendSlice(a, "</title><link href=\"");
try he.put(a, &out, url);
try out.appendSlice(a, "\"/><id>");
try he.put(a, &out, url);
try out.appendSlice(a, "</id><published>");
try out.appendSlice(a, try rfc(a, p.date_s));
try out.appendSlice(a, "</published><updated>");
try out.appendSlice(a, try rfc(a, @max(p.upd_s, p.date_s)));
try out.appendSlice(a, "</updated><summary>");
try he.put(a, &out, p.excerpt);
try out.appendSlice(a, "</summary>");
if (p.front.author.len > 0) {
try out.appendSlice(a, "<author><name>");
try he.put(a, &out, p.front.author);
try out.appendSlice(a, "</name></author>");
}
try out.appendSlice(a, "</entry>\n");
}
try out.appendSlice(a, "</feed>\n");
const rel = if (pre.len == 0) "feed.xml" else try std.mem.concat(a, u8, &.{ pre[1..], "/feed.xml" });
try b.outs.add(rel, out.items, "feeds", .data, "feeds");
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
