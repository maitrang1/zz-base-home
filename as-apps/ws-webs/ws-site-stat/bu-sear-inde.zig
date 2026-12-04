// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build the per-language search index shards
// Flo: per lang: posts of that lang > rows (text capped) > shards of N rows > search/<lang>/<n>.json + search/<lang>/index.json
// I/O: Bld, posts > outputs under search/<lang>/
// ===================================================================
const std = @import("std");
const bc = @import("bu-buil-ctxz.zig");
const pb = @import("bu-post-buil.zig");
const ot = @import("io-outp-text.zig");
const CF = .{ .shard_rows = @as(usize, 200), .text_max = @as(usize, 2000) };
pub fn run(b: *bc.Bld, posts: []const pb.Post) !void {
const a = b.a;
for (b.i18n.langs) |lang| {
const list = try pb.ofLang(a, posts, lang);
const shards = @max(1, (list.len + CF.shard_rows - 1) / CF.shard_rows);
var s: usize = 0;
while (s < shards) : (s += 1) {
const part = list[@min(list.len, s * CF.shard_rows)..@min(list.len, (s + 1) * CF.shard_rows)];
var rows: std.ArrayListUnmanaged([4][]const u8) = .empty;
for (part) |p| try rows.append(a, .{ b.path(p.path), p.front.title, p.excerpt, ot.utf8Cut(p.plain, CF.text_max) });
const body = try std.json.Stringify.valueAlloc(a, rows.items, .{});
try b.outs.add(try std.fmt.allocPrint(a, "search/{s}/{d}.json", .{ lang, s }), body, "search", .data, "search");
}
const ix = try std.fmt.allocPrint(a, "{{\"v\":1,\"shards\":{d},\"count\":{d}}}", .{ shards, list.len });
try b.outs.add(try std.fmt.allocPrint(a, "search/{s}/index.json", .{lang}), ix, "search", .data, "search");
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
