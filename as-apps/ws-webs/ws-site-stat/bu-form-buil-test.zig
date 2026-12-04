// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-form-buil.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-form-buil.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-form-buil.zig");
const bc = zsrc.bc;
const he = zsrc.he;
const Mode = zsrc.Mode;
const Text = zsrc.Text;
const modeOf = zsrc.modeOf;
const attr = zsrc.attr;
const build = zsrc.build;
const html = zsrc.html;
const T = zsrc.T;
test "post mode posts to /api/form with a honeypot, 2 lines" {
const a = std.testing.allocator;
const h = try build(a, .post, "me@x.com", T);
defer a.free(h);
try std.testing.expect(std.mem.indexOf(u8, h, "data-mode=\"post\" action=\"/api/form\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "name=\"website\"") != null);
const ta = std.mem.indexOf(u8, h, "<textarea").?;
const em = std.mem.indexOf(u8, h, "type=\"email\"").?;
const sd = std.mem.indexOf(u8, h, "k-form-send").?;
try std.testing.expect(ta < em and em < sd);
}
test "mail mode opens mailto, escapes the address, no honeypot" {
const a = std.testing.allocator;
const h = try build(a, .mail, "a\"b@x.com", T);
defer a.free(h);
try std.testing.expect(std.mem.indexOf(u8, h, "data-mode=\"mail\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "action=\"mailto:a&quot;b@x.com\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "name=\"website\"") == null);
}
test "off mode is empty" {
const a = std.testing.allocator;
const h = try build(a, .off, "", T);
try std.testing.expectEqual(@as(usize, 0), h.len);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
