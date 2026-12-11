// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for reading the gate tools' answers: claims (clean, flagged words, tool error), label (text, refusal, busy, no text), the claim text
// Flo: tool exit code + JSON > claimRead / stampRead > Res
// I/O: none (pure)
// Run: zig build test -Dfile=ru-queu-gate-test.zig
// ===================================================================
const std = @import("std"); const gt = @import("ru-queu-gate.zig"); const tt = std.testing;
fn word(res: gt.Res) []const u8 { return switch (res) { .okay => |one| one, .bloc => |one| one, .fail => |one| one }; }
test "claims: 0 clean, 3 lists the words, other exits fail" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expect((try gt.claimRead(aa, .{ .code = 0, .text = "{}" })) == .okay); const flag = try gt.claimRead(aa, .{ .code = 3, .text = "{\"hitz\":[{\"word\":\"cam kết\"},{\"word\":\"100%\"}]}" }); try tt.expect(flag == .bloc); try tt.expectEqualStrings("claim: cam kết 100%", word(flag)); try tt.expect((try gt.claimRead(aa, .{ .code = 2, .text = "" })) == .fail); try tt.expectEqualStrings("claim: flagged", word(try gt.claimRead(aa, .{ .code = 3, .text = "x" }))); }
test "label: 0 gives the stamped text, 4 the refusal code, 0 with no text fails" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("BOT\n\nx", word(try gt.stampRead(aa, .{ .code = 0, .text = "{\"text\":\"BOT\\n\\nx\"}" }))); try tt.expectEqualStrings("label: limit", word(try gt.stampRead(aa, .{ .code = 4, .text = "{\"code\":\"limit\"}" }))); try tt.expect((try gt.stampRead(aa, .{ .code = 0, .text = "{}" })) == .fail); try tt.expect((try gt.stampRead(aa, .{ .code = 1, .text = "" })) == .fail); }
test "label: a busy lock fails (retried), never blocks; claim text" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expect((try gt.stampRead(aa, .{ .code = 4, .text = "{\"code\":\"Locked\"}" })) == .fail); try tt.expectEqualStrings("t\nc\ns", try gt.chekText(aa, "t", "c", "s")); try tt.expectEqualStrings("t\nc", try gt.chekText(aa, "t", "c", "")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
