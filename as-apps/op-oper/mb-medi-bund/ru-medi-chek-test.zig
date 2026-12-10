// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the recount: clean after link, each gap kind found (bund, miss, nolk, file, size), at most 20 listed, all counted, read-only
// Flo: fake pb + Zalo (te-medi-fixt) > link live > damage one thing > chek > assert findings
// I/O: scratch folder only
// Run: zig build test -Dfile=ru-medi-chek-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-medi-fixt.zig");
const tt = std.testing;
fn seed(f: *fx.Fx) !void { try f.bundAdd("aaaa", "done", null); try f.membAdd("m1", "aaaa", 1, false, "photo", &.{"http://127.0.0.1/ok/1"}); try f.membAdd("m2", "aaaa", 2, false, "photo", &.{"http://127.0.0.1/ok/2"}); }
fn kinds(chk: anytype) ![]const u8 { var out: std.ArrayList(u8) = .empty; for (chk.find) |one| { try out.appendSlice(tt.allocator, one.kind); try out.append(tt.allocator, ' '); } return out.toOwnedSlice(tt.allocator); }
test "clean after link; before any link every member is missing" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try seed(&f); const none = try f.chek(); try tt.expect(!none.built); try tt.expectEqual(@as(u32, 2), none.miss); _ = try f.link(true); const one = try f.chek(); try tt.expect(one.built); try tt.expectEqual(@as(u32, 0), one.miss); try tt.expectEqual(@as(i64, 2), one.newz); }
test "a new pb bundle, a new member, a member with no link, a lost file and a wrong size are each found" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try seed(&f); _ = try f.link(true); const before = try f.dump(); try f.bundAdd("bbbb", "done", null); try f.membAdd("m3", "bbbb", 3, false, "photo", &.{"http://127.0.0.1/ok/3"}); try f.membAdd("m4", "bbbb", 4, false, "photo", &.{});
try std.Io.Dir.cwd().createDirPath(tt.io, f.dirz.filz); const good = try std.fmt.allocPrint(f.ar.allocator(), "{s}/ok.jpg", .{f.dirz.filz}); try std.Io.Dir.cwd().writeFile(tt.io, .{ .sub_path = good, .data = "abc" }); try f.oexe("UPDATE medi SET stat='done', file='cars/gone.jpg', byte=3 WHERE mess_iden='m1'; UPDATE medi SET stat='done', file='cars/ok.jpg', byte=9 WHERE mess_iden='m2';"); const mid = try f.dump();
const chk = try f.chek(); try tt.expectEqual(@as(u32, 5), chk.miss); const ks = try kinds(chk); defer tt.allocator.free(ks); try tt.expectEqualStrings("bund miss nolk file size ", ks); try tt.expectEqualStrings(mid, try f.dump()); try tt.expect(!std.mem.eql(u8, before, mid)); }
test "more than 20 gaps: 20 listed, all counted" { var f: fx.Fx = undefined; try f.init(); defer f.deinit(); try f.bundAdd("aaaa", "done", null); var ix: usize = 0; while (ix < 25) : (ix += 1) { const mess = try std.fmt.allocPrint(f.ar.allocator(), "m{d:0>2}", .{ix}); try f.membAdd(mess, "aaaa", @intCast(ix), false, "photo", &.{"http://127.0.0.1/ok/x"}); } const chk = try f.chek(); try tt.expectEqual(@as(u32, 25), chk.miss); try tt.expectEqual(@as(usize, 20), chk.find.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
