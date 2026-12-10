// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-asse-hash.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-asse-hash.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-asse-hash.zig");
const bc = zsrc.bc;
const kd = zsrc.kd;
const fa = zsrc.fa;
const CF = zsrc.CF;
const Item = zsrc.Item;
const stripBanner = zsrc.stripBanner;
const hashedName = zsrc.hashedName;
const isText = zsrc.isText;
const rewriteCss = zsrc.rewriteCss;
const run = zsrc.run;
test "banners are stripped; hashed names change with content" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("body{}\n", stripBanner("/* =====\nDes: x\n===== */\nbody{}\n/* ========================___THIS_IS_THE_END___========================\n===== */\n"));
try std.testing.expectEqualStrings("(x);\n", stripBanner("// =====\n// Des: y\n// =====\n(x);\n// ========================___THIS_IS_THE_END___========================\n// ===\n"));
const n1 = try hashedName(a, "fonts/a.woff2", "one");
const n2 = try hashedName(a, "fonts/a.woff2", "two");
try std.testing.expect(std.mem.startsWith(u8, n1, "fonts/a.") and std.mem.endsWith(u8, n1, ".woff2"));
try std.testing.expect(!std.mem.eql(u8, n1, n2));
var urls: std.StringHashMapUnmanaged([]const u8) = .empty;
try urls.put(a, "fonts/a.woff2", "/assets/fonts/a.1234.woff2");
try std.testing.expectEqualStrings("src:url(/assets/fonts/a.1234.woff2) url(missing.png)", try rewriteCss(a, "src:url(\"fonts/a.woff2\") url(missing.png)", "main.css", &urls));
}
test "kit assets become hashed outputs and asset vars" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var site = @import("cf-site-conf.zig").Site{};
site.domain.primary = "a.com";
var msg: []const u8 = "";
var b = try bc.init(std.testing.io, a, .{}, site, "/nonexistent-website-root", "a.com", .{}, &msg);
try run(&b);
try std.testing.expectEqual(@as(usize, 5), b.outs.files.items.len);
try std.testing.expect(@import("bu-toke-inje.zig").lookup(b.vars.items, "asset.header.css") != null);
const css = @import("bu-toke-inje.zig").lookup(b.vars.items, "asset.main.css").?.v;
try std.testing.expect(std.mem.startsWith(u8, css, "/assets/main.") and std.mem.endsWith(u8, css, ".css"));
const f = b.outs.get(css[1..]).?;
try std.testing.expect(std.mem.indexOf(u8, f.data.?, "Des:") == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
