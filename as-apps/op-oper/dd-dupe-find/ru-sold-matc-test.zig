// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for sold-line matching: same seller by model + year + text, latest wins a tie, another seller only on a plate, no match before the window or after the line
// Flo: sold line + Items > soldBest > Hit or null
// I/O: in-memory only
// Run: zig build test -Dfile=ru-sold-matc-test.zig
// ===================================================================
const std = @import("std"); const sm = @import("ru-sold-matc.zig"); const ps = @import("ru-pair-scor.zig"); const kn = @import("ru-keyz-norm.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing; const DAY: i64 = 86_400_000;
const BRAN = [_][]const u8{ "kia", "toyota" }; const NICH: cfgz.Nich = .{ .bran_list = &BRAN };
fn keyz(aa: std.mem.Allocator, text: []const u8) !kn.Keyz { return kn.keyzOf(aa, NICH, try kn.branMake(aa, &BRAN), text, &.{}); }
fn item(aa: std.mem.Allocator, iden: []const u8, sell: []const u8, frst: i64, text: []const u8) !ps.Item { return .{ .iden = iden, .sell = sell, .frst = frst, .keyz = try keyz(aa, text) }; }
test "same seller: the matching model + year; a tie goes to the latest listing; other models and later listings never match" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const items = [_]ps.Item{ try item(aa, "a", "s1", 10 * DAY, "Kia Sorento 2.5L Signature 2026 Odo 7000km"), try item(aa, "b", "s1", 20 * DAY, "Kia Sorento 2.5L Signature 2026 Odo 7000km"), try item(aa, "c", "s1", 25 * DAY, "Toyota Vios 1.5G 2020"), try item(aa, "d", "s1", 40 * DAY, "Kia Sorento 2.5L Signature 2026") };
const evnt: sm.Evnt = .{ .iden = "e1", .sell = "s1", .time = 30 * DAY, .keyz = try keyz(aa, "Ngừng giao dịch Kia Sorento 2.5L Signature 2026") }; const hit = sm.soldBest(NICH, &evnt, &items).?; try tt.expectEqual(@as(usize, 1), hit.indx); try tt.expectEqualStrings("sell", hit.whyz); try tt.expect(hit.scor >= 70); }
test "another seller matches only on the same plate; past the window nothing matches" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const items = [_]ps.Item{ try item(aa, "a", "s2", 10 * DAY, "Kia Sorento 2026 biển 30A-123.45"), try item(aa, "b", "s3", 10 * DAY, "Kia Sorento 2026") };
var evnt: sm.Evnt = .{ .iden = "e1", .sell = "s1", .time = 12 * DAY, .keyz = try keyz(aa, "Đã bán Kia Sorento 2026 30A-123.45") }; const hit = sm.soldBest(NICH, &evnt, &items).?; try tt.expectEqual(@as(usize, 0), hit.indx); try tt.expectEqual(@as(u32, 100), hit.scor); evnt.keyz = try keyz(aa, "Đã bán Kia Sorento 2026"); try tt.expect(sm.soldBest(NICH, &evnt, &items) == null); evnt.keyz = try keyz(aa, "Đã bán Kia Sorento 2026 30A-123.45"); evnt.time = 100 * DAY; try tt.expect(sm.soldBest(NICH, &evnt, &items) == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
