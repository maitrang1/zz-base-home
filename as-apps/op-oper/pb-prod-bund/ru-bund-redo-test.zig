// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests: a new rules version in the text app refreshes the fields of final bundles, nothing else
// Flo: fake sources > run > change a field and the version > run > field follows, text and warnings stay
// I/O: .zig-cache/tmp only
// ===================================================================
const std = @import("std"); const fx = @import("te-bund-fixt.zig");
test "a field the text app read again reaches the final bundle once; text and warnings stay" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); _ = try f.post(.{ .mess = "p1", .sec = 0, .kind = "photo" }); _ = try f.post(.{ .mess = "c1", .sec = 5, .text = "Vf9 plus 2024", .year = 2024 }); _ = try f.post(.{ .thre = "z9", .mess = "t1", .from = "u9", .sec = 2000, .kind = "photo" }); try f.sync(); try std.testing.expectEqual(@as(u32, 1), (try f.run(true)).bund);
try f.nich.exec("UPDATE extr SET pric_publ=1010000000 WHERE mess_iden='c1';"); try std.testing.expectEqual(@as(u32, 0), (try f.run(true)).redo);
try f.metaSet("rulv", "1"); try std.testing.expectEqual(@as(u32, 1), (try f.run(false)).redo); try std.testing.expectEqual(@as(i64, 0), try f.count("SELECT COUNT(*) FROM bund_fild WHERE fild='pric_publ';"));
try std.testing.expectEqual(@as(u32, 1), (try f.run(true)).redo); try std.testing.expectEqualStrings("1010000000", try f.text("SELECT valu FROM bund_fild WHERE fild='pric_publ';")); try std.testing.expectEqualStrings("Vf9 plus 2024", try f.text("SELECT text_join FROM bund;")); try std.testing.expectEqual(@as(i64, 0), try f.count("SELECT COUNT(*) FROM bund WHERE warn LIKE '%edit%';")); try std.testing.expectEqual(@as(u32, 0), (try f.run(true)).redo); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
