// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test the partner data folder and database name handling of a folder rename
// Flo: fake repo + partner folder with db files > run > folder and dbs renamed, refs patched, others kept > undo is byte-identical
// I/O: tmp dir > expects
// ===================================================================
const std = @import("std");
const fake = @import("te-mach-fake.zig");
const make = @import("te-ctxz-make.zig");
const flow = @import("ru-flow-main.zig");
const undo = @import("ru-flow-undo.zig");
const exit = @import("ct-exit-code.zig");
const part = @import("ru-flow-part.zig");
test "partOf splits top and glob, bad rows are ignored" {
const got = part.partOf("as-apps/=data/*/APPs") orelse return error.TestUnexpectedResult;
try std.testing.expectEqualStrings("as-apps", got.top);
try std.testing.expectEqualStrings("data/*/APPs", got.glob);
try std.testing.expect(part.partOf("nothing") == null and part.partOf("=x") == null);
}
test "app rename moves the data and partner folders and their dbs, patches db names and anchor paths; undo restores" {
var arna = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arna.deinit();
const allo = arna.allocator();
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const root = try fake.rootOf(allo, &tmp);
const pdir = "zz-tena/pn-part-data/a0/b0/c0/pa_x/APPs-zzOWN.com/dc-docs/";
const rels = [_][]const u8{ "zz-tena/as-apps/dc-docs/qq-tool/qq-tool.db", "p/as-apps/dc-docs/qq-tool/x.txt", "p/doc.md", pdir ++ "qq-tool/data/qq-tool-cars.db", pdir ++ "qq-tool/data/qq-tool-cars.db-wal", pdir ++ "qq-tool/data/qq-tool-cars.db.bak-1", "p/doc.md" };
try fake.putz(&tmp, rels[0], "root db");
try fake.putz(&tmp, "p/as-apps/dc-docs/qq-tool/x.txt", "self\n");
try fake.putz(&tmp, "p/doc.md", "qq-tool.db qq-tool-<nich>.db qq-tool-cars.db APPs-zzOWN.com/dc-docs/qq-tool/data; not xqq-tool-cars.db, qq-tool-test.zig or APPs-zzOWN.com/mk/qq-tool qq-tool-{s}.db <partner folder>/dc-docs/qq-tool/data\n");
try fake.putz(&tmp, pdir ++ "qq-tool/data/qq-tool-cars.db", "db");
try fake.putz(&tmp, pdir ++ "qq-tool/data/qq-tool-cars.db-wal", "wal");
try fake.putz(&tmp, pdir ++ "qq-tool/data/qq-tool-cars.db.bak-1", "bak");
const before = try fake.dumpz(allo, &tmp, &rels);
const repo = try std.fmt.allocPrint(allo, "{s}/p", .{root});
var aw: std.Io.Writer.Allocating = .init(allo);
const ctxz = try make.make(allo, &aw.writer, root, .{ .repo_loca_wind = repo, .repo_loca_unix = repo }, false);
const rsl = try flow.runFlow(&ctxz, try std.fmt.allocPrint(allo, "{s}/as-apps/dc-docs/qq-tool", .{repo}), try std.fmt.allocPrint(allo, "{s}/as-apps/dc-docs/qq-tooz", .{repo}), .{});
try std.testing.expectEqual(exit.Code.okay, rsl.code);
try std.testing.expectEqual(@as(usize, 5), rsl.mirr);
try std.testing.expectEqualStrings("qq-tooz.db qq-tooz-<nich>.db qq-tooz-cars.db APPs-zzOWN.com/dc-docs/qq-tooz/data; not xqq-tool-cars.db, qq-tool-test.zig or APPs-zzOWN.com/mk/qq-tool qq-tooz-{s}.db <partner folder>/dc-docs/qq-tooz/data\n", try fake.readz(allo, &tmp, "p/doc.md"));
try std.testing.expect(fake.hasz(&tmp, "zz-tena/as-apps/dc-docs/qq-tooz/qq-tooz.db"));
try std.testing.expect(fake.hasz(&tmp, pdir ++ "qq-tooz/data/qq-tooz-cars.db") and fake.hasz(&tmp, pdir ++ "qq-tooz/data/qq-tooz-cars.db-wal") and fake.hasz(&tmp, pdir ++ "qq-tooz/data/qq-tool-cars.db.bak-1"));
const ur = try undo.undoRun(&ctxz, rsl.id, .{ .live = true });
try std.testing.expectEqual(exit.Code.okay, ur.code);
try std.testing.expectEqualSlices(u8, before, try fake.dumpz(allo, &tmp, &rels));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
