// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the app verdict: did not run, exit not 0 (with msg), no JSON, ok false, green; note clipped at a letter boundary
// Flo: appJudge cases > stat + note
// I/O: none
// Run: zig build test -Dfile=ru-chek-appz-test.zig
// ===================================================================
const std = @import("std"); const ca = @import("ru-chek-appz.zig"); const tt = std.testing;
test "verdicts" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("redz", (try ca.appJudge(aa, null, "")).stat); try tt.expectEqualStrings("exit 2: bad usage", (try ca.appJudge(aa, 2, "{\"ok\":false,\"msg\":\"bad usage\"}")).note); try tt.expectEqualStrings("exit 1", (try ca.appJudge(aa, 1, "boom")).note); try tt.expectEqualStrings("exit 0 but no JSON object", (try ca.appJudge(aa, 0, "plain text")).note); try tt.expectEqualStrings("exit 0 but no JSON object", (try ca.appJudge(aa, 0, "[1,2]")).note);
try tt.expectEqualStrings("ok false: db busy", (try ca.appJudge(aa, 0, "{\"ok\":false,\"msg\":\"db busy\"}")).note); const good = try ca.appJudge(aa, 0, " {\"ok\":true,\"n\":3}\n"); try tt.expectEqualStrings("gren", good.stat); try tt.expectEqualStrings("", good.note); try tt.expectEqualStrings("gren", (try ca.appJudge(aa, 0, "{\"cmd\":\"status\"}")).stat); }
test "clip keeps whole letters" { var bufz: [300]u8 = undefined; for (0..150) |ix| { bufz[ix * 2] = 0xC4; bufz[ix * 2 + 1] = 0x91; } const long: []const u8 = &bufz; const cut = ca.clip(long); try tt.expect(cut.len <= 200); try tt.expect(std.unicode.utf8ValidateSlice(cut)); try tt.expectEqualStrings("short", ca.clip("short")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
