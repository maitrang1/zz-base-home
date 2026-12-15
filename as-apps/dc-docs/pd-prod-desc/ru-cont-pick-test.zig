// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the contact line patterns: the list, stable pick, swap
// Flo: the built-in list is sound > pick is stable and varied > only the last paragraph changes
// I/O: none
// Run: zig build test -Dfile=ru-cont-pick-test.zig
// ===================================================================
const std = @import("std"); const cont = @import("ru-cont-pick.zig"); const mauz = @import("ru-cont-mauz.zig"); const cfgz = @import("cf-conf-load.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const tt = std.testing;
test "80 different patterns, each with its three slots and no digit" { try tt.expectEqual(@as(usize, 80), mauz.LIST.len); for (mauz.LIST, 0..) |one, at| { for ([_][]const u8{ "{giá}", "{cont}", "{code}" }) |slot| try tt.expect(std.mem.count(u8, one, slot) == 1); try tt.expectEqual(@as(usize, 3), std.mem.count(u8, one, "{")); for (one) |chr| try tt.expect(!std.ascii.isDigit(chr)); for (mauz.LIST[at + 1 ..]) |two| try tt.expect(!std.mem.eql(u8, one, two)); } }
test "one car keeps its pattern, cars differ, only the contact line changes" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const list: []const []const u8 = &.{ "A {giá} {cont} {code}", "B {code} {giá} {cont}", "C {cont} {code} {giá}" };
var seen: [3]bool = @splat(false); for (0..40) |num| { const code = try std.fmt.allocPrint(aa, "cars_{d}", .{num}); const got = cont.mauOf(list, code); try tt.expectEqualStrings(got, cont.mauOf(list, code)); seen[got[0] - 'A'] = true; } try tt.expect(seen[0] and seen[1] and seen[2]);
var vals: tmpl.Vals = @splat(""); vals[tmpl.slotAt("pric").?] = "585 triệu"; vals[tmpl.slotAt("cont").?] = "Zalo: x"; vals[tmpl.slotAt("code").?] = "cars_A"; const nich: cfgz.Nich = .{ .cont_pick = true }; const form = "Xe {bran}.\nSale: {pric} - {cont} - Code: {code}."; const text = "Xe tốt.\n\nSale: 585 triệu - Zalo: x - Code: cars_A.";
var line: []const u8 = cont.mauOf(&mauz.LIST, "cars_A"); for ([_][]const u8{ "{giá}", "{cont}", "{code}" }, [_][]const u8{ "585 triệu", "Zalo: x", "cars_A" }) |slot, valu| line = try std.mem.replaceOwned(u8, aa, line, slot, valu); try tt.expectEqualStrings(try std.fmt.allocPrint(aa, "Xe tốt.\n\n{s}", .{line}), try cont.apply(aa, nich, form, vals, text)); try tt.expectEqualStrings(text, try cont.apply(aa, .{}, form, vals, text)); try tt.expectEqualStrings(text, try cont.apply(aa, nich, "Xe {bran}.", vals, text)); try tt.expectEqualStrings("Xe tốt.", try cont.apply(aa, nich, form, vals, "Xe tốt.")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
