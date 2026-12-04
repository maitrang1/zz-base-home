// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the outbox adapter
// Flo: save a photo > copy holds the bytes, note holds where it goes > odd keys become safe names > no .part left
// I/O: nt-outb-writ.zig + te-fixt-send.zig
// Run: zig build test -Dfile=nt-outb-writ-test.zig
// ===================================================================
const std = @import("std"); const outb = @import("nt-outb-writ.zig"); const base = @import("nt-vend-base.zig"); const fixt = @import("te-fixt-send.zig");
fn readz(fx: *fixt.Fx, rela: []const u8) ![]u8 { return std.Io.Dir.cwd().readFileAlloc(std.testing.io, try std.fmt.allocPrint(fx.vctx.allo, "{s}/{s}", .{ fx.vctx.dirz, rela }), fx.vctx.allo, .limited(4096)); }
test "the photo copy and its note land in the outbox; the result names the copy" { var fx: fixt.Fx = undefined; try fx.init(false, "", .{}); defer fx.fini(); const res = outb.save(fx.vctx, "main:front-2027", fixt.LOCA, .{ .idzz = "front-2027", .loca = "main", .file = "shop/front.jpg", .cate = "COVER", .desc = "Mặt tiền" }, "BYTES", "jpg"); try std.testing.expectEqual(base.Kind.okay, res.kind); try std.testing.expectEqualStrings("outb/main-front-2027.jpg", res.name); try std.testing.expectEqualStrings("BYTES", try readz(&fx, "outb/main-front-2027.jpg")); const note = try std.json.parseFromSliceLeaky(std.json.Value, fx.vctx.allo, try readz(&fx, "outb/main-front-2027.json"), .{}); try std.testing.expectEqualStrings("COVER", note.object.get("category").?.string); try std.testing.expectEqualStrings("Mặt tiền", note.object.get("caption").?.string); try std.testing.expectEqualStrings("locations/2", note.object.get("location").?.string); try std.testing.expectEqualStrings("shop/front.jpg", note.object.get("source").?.string); try std.testing.expect(!fx.have("outb/main-front-2027.jpg.part")); }
test "path tricks in a key cannot leave the outbox" { var fx: fixt.Fx = undefined; try fx.init(false, "", .{}); defer fx.fini(); const res = outb.save(fx.vctx, "../../evil:x/y\\z", fixt.LOCA, .{}, "B", "png"); try std.testing.expectEqual(base.Kind.okay, res.kind); try std.testing.expectEqualStrings("outb/------evil-x-y-z.png", res.name); try std.testing.expect(fx.have("outb/------evil-x-y-z.png")); try std.testing.expect(fx.have("outb/------evil-x-y-z.json")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
