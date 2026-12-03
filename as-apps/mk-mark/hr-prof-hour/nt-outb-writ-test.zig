// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the outbox adapter
// Flo: write a post > file holds the body > odd keys become safe names > rewrite is atomic and leaves no .part
// I/O: nt-outb-writ.zig + te-fixt-send.zig
// Run: zig build test -Dfile=nt-outb-writ-test.zig
// ===================================================================
const std = @import("std"); const outb = @import("nt-outb-writ.zig"); const base = @import("nt-vend-base.zig"); const fixt = @import("te-fixt-send.zig");
test "the body lands in outb/<key>.json and the result names it" { var fx: fixt.Fx = undefined; try fx.init(false, "", .{}); defer fx.fini(); const res = outb.post(fx.vctx, "main:tet-2027", "{\"a\":1}"); try std.testing.expectEqual(base.Kind.okay, res.kind); try std.testing.expectEqualStrings("outb/main-tet-2027.json", res.name); const path = try std.fmt.allocPrint(fx.vctx.allo, "{s}/outb/main-tet-2027.json", .{fx.vctx.dirz}); const byte = try std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, fx.vctx.allo, .limited(1024)); try std.testing.expectEqualStrings("{\"a\":1}", byte); try std.testing.expect(!fx.have("outb/main-tet-2027.json.part")); }
test "path tricks in a key cannot leave the outbox" { var fx: fixt.Fx = undefined; try fx.init(false, "", .{}); defer fx.fini(); const res = outb.post(fx.vctx, "../../evil:x/y\\z", "{}"); try std.testing.expectEqual(base.Kind.okay, res.kind); try std.testing.expectEqualStrings("outb/------evil-x-y-z.json", res.name); try std.testing.expect(fx.have("outb/------evil-x-y-z.json")); }
test "a second write replaces the first cleanly" { var fx: fixt.Fx = undefined; try fx.init(false, "", .{}); defer fx.fini(); _ = outb.post(fx.vctx, "k", "one"); _ = outb.post(fx.vctx, "k", "two"); const path = try std.fmt.allocPrint(fx.vctx.allo, "{s}/outb/k.json", .{fx.vctx.dirz}); try std.testing.expectEqualStrings("two", try std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, fx.vctx.allo, .limited(64))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
