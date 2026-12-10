// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the AI prompt and answer check: text lines only, numbers masked, one line per message, last N kept; answer JSON found inside chatter, wrong shapes refused, lists capped
// Flo: fixed messages / answers > promMake / answRead > expected text
// I/O: none (pure)
// Run: zig build test -Dfile=ru-dige-prom-test.zig
// ===================================================================
const std = @import("std"); const pm = @import("ru-dige-prom.zig"); const mr = @import("st-mess-read.zig"); const tt = std.testing; const eq = tt.expectEqual; const es = tt.expectEqualStrings;
fn has(text: []const u8, part: []const u8) bool { return std.mem.indexOf(u8, text, part) != null; }
fn mm(mins: i64, name: []const u8, kind: []const u8, text: []const u8) mr.Mess { return .{ .from = "u", .name = name, .tsms = mins * 60_000 - 7 * 3_600_000, .kind = kind, .text = text }; }
test "promMake: header, HH:MM name: text, masked, flat lines, photos skipped, last N only" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const mess = [_]mr.Mess{ mm(61, "A", "text", "first"), mm(62, "B", "photo", ""), mm(125, "", "text", "lh 0987654321\nnhé"), mm(600, "C", "text", "last one") };
const all = try pm.promMake(aa, "Group", "2026-12-08", &mess, 420, 10); try tt.expect(has(all, "ONE JSON object")); try tt.expect(has(all, "group: Group\nday: 2026-12-08\n")); try tt.expect(has(all, "01:01 A: first\n")); try tt.expect(has(all, "02:05 ?: lh ### nhé\n")); try tt.expect(!has(all, "0987654321")); try tt.expect(!has(all, " B: "));
const two = try pm.promMake(aa, "Group", "2026-12-08", &mess, 420, 2); try tt.expect(!has(two, "A: first")); try tt.expect(has(two, "lh ###")); try tt.expect(has(two, "10:00 C: last one\n")); }
test "answRead: JSON inside chatter ok, unknown keys dropped; no JSON, wrong shape, empty refused; lists capped at 5" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const good = try pm.answRead(aa, "Sure:\n{\"topics\":[\" xe \",\"\"],\"decisions\":[\"chốt 600\"],\"questions\":[],\"x\":2}\nbye"); try es("{\"topics\":[\"xe\"],\"decisions\":[\"chốt 600\"],\"questions\":[]}", good.okay);
try es("AI answer has no JSON object", (try pm.answRead(aa, "nothing")).fail); try es("AI answer has no JSON object", (try pm.answRead(aa, "} {")).fail); try es("AI answer is not the asked JSON shape", (try pm.answRead(aa, "{\"topics\":\"one\"}")).fail); try es("AI answer is empty", (try pm.answRead(aa, "{\"topics\":[],\"questions\":[\" \"]}")).fail);
const many = try pm.answRead(aa, "{\"topics\":[\"1\",\"2\",\"3\",\"4\",\"5\",\"6\",\"7\"]}"); const back = try std.json.parseFromSliceLeaky(pm.Summ, aa, many.okay, .{}); try eq(@as(usize, 5), back.topics.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
