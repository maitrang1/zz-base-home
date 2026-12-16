// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the copy order and age: the oldest waiting bundle is finished first; photos older than copy_aged_hour are never picked
// Flo: fake pb + Zalo (te-medi-fixt) + mock server (te-mock-serv) > link live > copy (fixed clock, no pace sleeps) > assert picks and rows
// I/O: scratch folder + loopback port only
// Run: zig build test -Dfile=ru-copy-aged-test.zig
// ===================================================================
const std = @import("std"); const fx = @import("te-medi-fixt.zig"); const ms = @import("te-mock-serv.zig"); const nh = @import("nt-http-down.zig");
const tt = std.testing;
fn memb(f: *fx.Fx, mk: *ms.Mock, mess: []const u8, bund: []const u8, sec: i64, path: []const u8) !void { try f.membAdd(mess, bund, sec, false, "photo", &.{try mk.url(f.ar.allocator(), path)}); }
fn stat(f: *fx.Fx, mess: []const u8) ![]const u8 { const sqlz = try std.fmt.allocPrintSentinel(f.ar.allocator(), "SELECT stat FROM medi WHERE mess_iden='{s}';", .{mess}, 0); return f.text(sqlz); }
fn setup(f: *fx.Fx, mk: *ms.Mock) !void { try f.init(); try mk.start(std.testing.io); try f.bundAdd("aaaa", "done", null); try f.bundAdd("bbbb", "done", null); }
test "photos older than copy_aged_hour are not picked; 0 picks them again" { var f: fx.Fx = undefined; var mk: ms.Mock = undefined; try setup(&f, &mk); defer f.deinit(); defer mk.halt(); defer nh.waitIdle(std.testing.io, 10_000);
try memb(&f, &mk, "m1", "aaaa", 10, "/ok/a"); try memb(&f, &mk, "m2", "aaaa", -100000, "/ok/b"); _ = try f.link(true);
const fresh = try f.copy(false, null, false); try tt.expectEqual(@as(u32, 1), fresh.picked);
f.conf.copy_aged_hour = 0; const all = try f.copy(false, null, false); try tt.expectEqual(@as(u32, 2), all.picked); }
test "the oldest waiting bundle is finished before a newer one starts" { var f: fx.Fx = undefined; var mk: ms.Mock = undefined; try setup(&f, &mk); defer f.deinit(); defer mk.halt(); defer nh.waitIdle(std.testing.io, 10_000);
try memb(&f, &mk, "m1", "aaaa", 1, "/ok/a"); try memb(&f, &mk, "m2", "bbbb", 3, "/ok/b"); try memb(&f, &mk, "m3", "aaaa", 6, "/ok/c"); try memb(&f, &mk, "m4", "bbbb", 4, "/ok/d"); _ = try f.link(true);
const rep = try f.copy(true, 2, false); try tt.expectEqual(@as(u32, 2), rep.fetched);
try tt.expectEqualStrings("done", try stat(&f, "m1")); try tt.expectEqualStrings("done", try stat(&f, "m3")); try tt.expectEqualStrings("new", try stat(&f, "m2")); try tt.expectEqualStrings("new", try stat(&f, "m4")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
