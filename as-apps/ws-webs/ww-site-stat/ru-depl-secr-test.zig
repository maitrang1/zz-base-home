// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-depl-secr.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-depl-secr.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-depl-secr.zig");
const ctxm = zsrc.ctxm;
const fa = zsrc.fa;
const CF = zsrc.CF;
const fromFile = zsrc.fromFile;
const secrDir = zsrc.secrDir;
const secrFile = zsrc.secrFile;
const secrHome = zsrc.secrHome;
const fileOf = zsrc.fileOf;
const secret = zsrc.secret;
const missMsg = zsrc.missMsg;
test "secrets file lines: NAME=value, quotes and spaces trimmed, comments skipped" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("abc", fromFile(a, "# token\nOTHER=1\nCLOUDFLARE_API_TOKEN = \"abc\"\n", "CLOUDFLARE_API_TOKEN").?);
try std.testing.expect(fromFile(a, "X=1", "Y") == null);
try std.testing.expect(fromFile(a, "# Y=1\nY\n", "Y") == null);
}
test "secrets dir: ~ expands to home, a plain path stays, no home = null" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const sep = std.fs.path.sep_str;
try std.testing.expectEqualStrings("/h" ++ sep ++ ".zz-base-secr/as-apps/ws-webs/ww-site-stat", secrDir(a, "~/.zz-base-secr/as-apps/ws-webs/ww-site-stat", "/h").?);
try std.testing.expectEqualStrings("/h", secrDir(a, "~", "/h").?);
try std.testing.expectEqualStrings("/tmp/secr", secrDir(a, "/tmp/secr", null).?);
try std.testing.expect(secrDir(a, "~/x", null) == null);
try std.testing.expect(secrDir(a, "~/x", "") == null);
}
test "secrets file: folder gets <site>.env, --secrets may name the file itself" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const io = std.testing.io;
const sep = std.fs.path.sep_str;
try std.testing.expectEqualStrings("/h" ++ sep ++ "s" ++ sep ++ "shop.com.env", secrFile(io, a, null, "~/s", "/h", "shop.com").?);
try std.testing.expectEqualStrings("/abs" ++ sep ++ "shop.com.env", secrFile(io, a, null, "/abs", null, "shop.com").?);
try std.testing.expectEqualStrings("." ++ sep ++ "shop.com.env", secrFile(io, a, ".", "~/s", null, "shop.com").?);
try std.testing.expectEqualStrings("/nonexistent-ws-secr/tok.env", secrFile(io, a, "/nonexistent-ws-secr/tok.env", "~/s", "/h", "shop.com").?);
try std.testing.expect(secrFile(io, a, null, "~/s", null, "shop.com") == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
