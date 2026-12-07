// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-expo-line: pn-part-dire import line shape
// Flo: sample lead > make line > parse back > assert keys and meta
// I/O: none (pure)
// Run: zig build test -Dfile=ru-expo-line-test.zig
// ===================================================================
const std = @import("std"); const expo = @import("ru-expo-line.zig"); const rows = @import("st-lead-rows.zig");
const es = std.testing.expectEqualStrings;
fn lead(name: []const u8, phon: []const u8, cidz: []const u8) rows.Lead { return .{ .leid = "ld_1", .phon = phon, .mail = "ann@ex.co", .name = name, .cidz = cidz, .firs_srcz = "qrcd", .firs_tagz = "shop1", .firs_timz = 1, .last_srcz = "form", .last_tagz = "t", .last_timz = 2, .purp = "mark", .word = "w", .cons_timz = 2 }; }
test "full lead: mail, name, phone and meta with source, chat id, consent flag, tags" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const text = try expo.lineMake(allo, lead("Ann Lê", "+84901234567", "z-9")); try std.testing.expect(std.mem.indexOfScalar(u8, text, '\n') == null); const valu = try std.json.parseFromSliceLeaky(std.json.Value, allo, text, .{}); try es("ann@ex.co", valu.object.get("mail").?.string); try es("Ann Lê", valu.object.get("full_name").?.string); try es("+84901234567", valu.object.get("phon").?.string); const meta = valu.object.get("meta").?.object; try es("qrcd:shop1", meta.get("sour_name").?.string); try es("z-9", meta.get("chat_iden").?.string); try std.testing.expect(meta.get("cons_flag").?.bool); try es("lead", meta.get("tags").?.array.items[0].string); try es("qrcd:shop1", meta.get("tags").?.array.items[1].string); try std.testing.expect(valu.object.get("leid") == null); }
test "empty name, phone and chat id are left out, never sent as empty" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const text = try expo.lineMake(allo, lead("", "", "")); const valu = try std.json.parseFromSliceLeaky(std.json.Value, allo, text, .{}); try std.testing.expect(valu.object.get("full_name") == null); try std.testing.expect(valu.object.get("phon") == null); try std.testing.expect(valu.object.get("meta").?.object.get("chat_iden") == null); try std.testing.expectEqual(@as(usize, 2), valu.object.count()); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
