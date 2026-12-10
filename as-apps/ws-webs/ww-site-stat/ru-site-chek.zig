// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Check internal links and images point to files
// Flo: dry build outputs > set of paths > each html: href/src/srcset root links (base stripped) > target = file | dir/index.html | file/index.html ? ok : finding
// I/O: arena, outputs of a dry build, base path > Finding list (page, link)
// ===================================================================
pub const std = @import("std");
pub const os = @import("fs-outp-setz.zig");
pub const ha = @import("pa-html-attr.zig");
pub const Finding = struct { page: []const u8, link: []const u8 };
pub const Ctx = struct { a: std.mem.Allocator, have: *const std.StringHashMapUnmanaged(void), base: []const u8, page: []const u8, found: *std.ArrayListUnmanaged(Finding) };
pub fn targetOk(have: *const std.StringHashMapUnmanaged(void), a: std.mem.Allocator, rel: []const u8) bool {
if (rel.len == 0) return have.contains("index.html");
if (have.contains(rel)) return true;
if (rel[rel.len - 1] == '/') return have.contains(std.mem.concat(a, u8, &.{ rel, "index.html" }) catch return false);
return have.contains(std.mem.concat(a, u8, &.{ rel, "/index.html" }) catch return false);
}
pub fn seeUrl(ctx: *anyopaque, a: std.mem.Allocator, _: []const u8, _: []const u8, url: []const u8) anyerror!?[]const u8 {
const c: *Ctx = @ptrCast(@alignCast(ctx));
if (url.len < 1 or url[0] != '/' or (url.len > 1 and url[1] == '/')) return null;
var u = url;
if (c.base.len > 0) {
if (!std.mem.startsWith(u8, u, c.base)) return null;
u = u[c.base.len..];
}
const q = std.mem.indexOfAny(u8, u, "?#") orelse u.len;
const path = u[1..q];
if (!targetOk(c.have, a, path)) try c.found.append(c.a, .{ .page = c.page, .link = url });
return null;
}
pub fn links(a: std.mem.Allocator, files: []const os.OutFile, base: []const u8) ![]const Finding {
var have: std.StringHashMapUnmanaged(void) = .empty;
for (files) |f| if (f.class != .host) try have.put(a, f.rel, {});
var found: std.ArrayListUnmanaged(Finding) = .empty;
for (files) |f| {
if (f.class != .html) continue;
var c = Ctx{ .a = a, .have = &have, .base = base, .page = f.rel, .found = &found };
_ = try ha.eachUrl(a, f.data orelse continue, &c, seeUrl);
}
return found.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
