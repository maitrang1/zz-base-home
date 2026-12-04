// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for lc-lang-load.zig
// Flo: alias every decl of the source > run its tests
// I/O: lc-lang-load.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("lc-lang-load.zig");
const fa = zsrc.fa;
const kd = zsrc.kd;
const sc = zsrc.sc;
const CF = zsrc.CF;
const LangInfo = zsrc.LangInfo;
const Strings = zsrc.Strings;
const LoadErro = zsrc.LoadErro;
const I18n = zsrc.I18n;
const flatten = zsrc.flatten;
const locked = zsrc.locked;
const parseStrings = zsrc.parseStrings;
const masterList = zsrc.masterList;
const stringsPath = zsrc.stringsPath;
const load = zsrc.load;
test "locked key groups are found by their first part" {
const g = [_][]const u8{ "nav", "side" };
try std.testing.expect(locked(&g, "nav.home"));
try std.testing.expect(locked(&g, "side.recent"));
try std.testing.expect(!locked(&g, "post.next"));
try std.testing.expect(!locked(&g, "navx.a"));
}
test "strings flatten, fall back to the default then the kit, count the misses" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
try fa.writeAtomic(io, a, try fa.under(a, root, "i18n/en.json"), "{\"home\":{\"sub\":\"Welcome\"},\"only_en\":\"E\"}");
try fa.writeAtomic(io, a, try fa.under(a, root, "i18n/langs/vi.json"), "{\"home\":{\"sub\":\"Chao\"}}");
var site = sc.Site{};
site.translate.en_keys = &.{};
site.langs.list = &.{"vi"};
var bad: []const u8 = "";
var i = try load(io, a, root, site, "", &bad);
try std.testing.expectEqualStrings("Chao", i.get("vi", "home.sub").?);
try std.testing.expectEqualStrings("E", i.get("vi", "only_en").?);
try std.testing.expectEqualStrings("Home", i.get("vi", "nav.home").?);
try std.testing.expectEqual(@as(?[]const u8, null), i.get("vi", "nope"));
try std.testing.expectEqual(@as(usize, 2), i.missing);
try std.testing.expectEqualStrings("/vi", i.prefix("vi"));
try std.testing.expectEqualStrings("", i.prefix("en"));
try std.testing.expectEqualStrings("Tiếng Việt", i.infoOf("vi").name);
site.langs.list = &.{"xx"};
try std.testing.expectError(LoadErro.UnknownLang, load(io, a, root, site, "", &bad));
try fa.writeAtomic(io, a, try fa.under(a, root, "i18n/en.json"), "{\"n\":1}");
site.langs.list = &.{};
try std.testing.expectError(LoadErro.BadStrings, load(io, a, root, site, "", &bad));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
