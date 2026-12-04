// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-inbx-batc: one file, a folder of files sorted, a file already read in full is skipped, missing source is reported
// Flo: tmp files > inbxRun > assert counts, applied creators, skip-on-repeat
// I/O: scratch files under .zig-cache/tmp only
// Run: zig build test -Dfile=ru-inbx-batc-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-mast-fixt.zig"); const batc = @import("ru-inbx-batc.zig"); const ksto = @import("st-mast-kocz.zig"); const cfgz = @import("cf-conf-load.zig");
const allo = std.testing.allocator;
const L1 = "{\"idkz\":\"a:1\",\"kind\":\"kocz.shor\",\"plat\":\"tiktok\",\"hand\":\"ann\",\"timz\":1796000000000}\n";
const L2 = "{\"idkz\":\"a:2\",\"kind\":\"kocz.samp.ship\",\"plat\":\"tiktok\",\"hand\":\"ann\",\"timz\":1796000000001}\nbad line\n";
test "one file: applies rows, a bad line is counted, a repeat run skips the unchanged file" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); const dirz = try fixt.dirOf(allo, &tmpz); defer allo.free(dirz); var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); try fixt.writTxt(allo, dirz, "f.ndj", L1); const path = try std.fmt.allocPrint(aa, "{s}/f.ndj", .{dirz});
const pram: batc.Pram = .{ .gpaz = allo, .iozz = std.testing.io, .conf = .{}, .dirz = dirz, .batc = 2, .live = true, .nowz = fixt.BASE }; const one = try batc.inbxRun(pram, &dbzz, aa, &.{path}); try std.testing.expectEqual(@as(u64, 1), one.files); try std.testing.expectEqual(@as(u64, 1), one.applied); try std.testing.expectEqual(@as(usize, 1), (try ksto.page(&dbzz, aa, .{}, 10, 0)).len);
const two = try batc.inbxRun(pram, &dbzz, aa, &.{path}); try std.testing.expectEqual(@as(u64, 0), two.files); try std.testing.expectEqual(@as(u64, 1), two.files_skipped); try std.testing.expectEqual(@as(u64, 0), two.rows); }
test "a folder is read in sorted file-name order, and a bad line is a row error without stopping the file" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); const dirz = try fixt.dirOf(allo, &tmpz); defer allo.free(dirz); var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); const sub = try std.fmt.allocPrint(aa, "{s}/box", .{dirz}); try std.Io.Dir.cwd().createDirPath(std.testing.io, sub); try fixt.writTxt(allo, sub, "b.ndj", L2); try fixt.writTxt(allo, sub, "a.ndj", L1); try fixt.writTxt(allo, sub, "skip.txt", "not ndj");
const pram: batc.Pram = .{ .gpaz = allo, .iozz = std.testing.io, .conf = .{}, .dirz = dirz, .batc = 2, .live = true, .nowz = fixt.BASE }; const one = try batc.inbxRun(pram, &dbzz, aa, &.{sub}); try std.testing.expectEqual(@as(u64, 2), one.files); try std.testing.expectEqual(@as(u64, 1), one.bad); try std.testing.expectEqual(@as(u64, 2), one.applied); try std.testing.expect(one.errors_file.len > 0); }
test "a missing source is reported, not an error; dry run changes nothing" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); const dirz = try fixt.dirOf(allo, &tmpz); defer allo.free(dirz); var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); const nope = try std.fmt.allocPrint(aa, "{s}/nope", .{dirz});
const pram: batc.Pram = .{ .gpaz = allo, .iozz = std.testing.io, .conf = .{}, .dirz = dirz, .batc = 2, .live = false, .nowz = fixt.BASE }; const one = try batc.inbxRun(pram, &dbzz, aa, &.{nope}); try std.testing.expectEqual(@as(usize, 1), one.missing.len); try std.testing.expectEqual(@as(i64, 0), try ksto.countAll(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
