// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for the photo route guard and its setting
// Flo: good and bad paths > guard verdicts; settings text > media folder
// I/O: strings > pass or fail
// ===================================================================
const std = @import("std"); const medi = @import("sv-serv-medi.zig"); const stor = @import("store");
const tszz = std.testing;
test "only photos below the folder pass" { try tszz.expect(medi.relOkay("a000/b000/c000/pa_x/APPs-zzOWN.com/de-desi/px-imag-batc/data/cars/fbmp/00/ab.jpg")); try tszz.expect(medi.relOkay("x.PNG")); for ([_][]const u8{ "", "/etc/a.jpg", "../a.jpg", "a/../b.jpg", "a//b.jpg", ".hide.jpg", "C:/a.jpg", "a\\b.jpg", "%2e%2e/a.jpg", "a b.jpg", "data.db", "a.jpg/", "a.js" }) |bad| try tszz.expect(!medi.relOkay(bad)); }
test "no media setting means off; a set folder is used as is" { var aren = std.heap.ArenaAllocator.init(tszz.allocator); defer aren.deinit(); const allo = aren.allocator(); _ = stor.confApply(allo, "{}"); try tszz.expect((try stor.mediaBase(allo)) == null); _ = stor.confApply(allo, "{\"media_dirz_wind\":\"C:\\\\p\",\"media_dirz_unix\":\"/p\"}"); try tszz.expect(std.mem.endsWith(u8, (try stor.mediaBase(allo)).?, "p")); _ = stor.confApply(allo, "{\"media_dirz_wind\":\"C:/A B/p q\",\"media_dirz_unix\":\"/A B/p q\"}"); try tszz.expect(std.mem.endsWith(u8, (try stor.mediaBase(allo)).?, "p q")); try tszz.expect(stor.confApply(allo, "{\"media_dirz_wind\":\"C:/a/../b\",\"media_dirz_unix\":\"/a/../b\"}") != null); _ = stor.confApply(allo, "{}"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
