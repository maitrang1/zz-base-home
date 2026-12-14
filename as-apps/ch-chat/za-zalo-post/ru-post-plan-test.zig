// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the send plan
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=ru-post-plan-test.zig
// ===================================================================
const std = @import("std"); const plan = @import("ru-post-plan.zig"); const load = @import("ru-post-load.zig"); const sent = @import("st-post-sent.zig"); const cfgz = @import("cf-conf-load.zig"); const T = std.testing;
const NOON: i64 = 100 * 86400000 + 5 * 3600000; const GRPS = [_]load.Grup{ .{ .name = "A" }, .{ .name = "B" }, .{ .name = "C" } }; const ITMS = [_][]const u8{ "f:1", "text" };
fn run(alo: std.mem.Allocator, conf: cfgz.Conf, sto: ?*sent.Sent, now: i64, again: bool) ![]const plan.Task { return plan.plan(alo, conf, sto, "p1", &GRPS, &ITMS, 2, .{ .now = now, .again = again }); }
test "fresh post: all groups get all items, versions differ, run limit holds the rest" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const got = try run(aren.allocator(), .{ .run_grou_maxz = 2 }, null, NOON, false); try T.expect(got[0].state == .send and got[1].state == .send and got[2].why == .run_limit); try T.expect(got[0].vari != got[1].vari); try T.expectEqual(@as(usize, 2), got[0].items.len); }
test "closed hours hold everything" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const got = try run(aren.allocator(), .{}, null, NOON - 8 * 3600000, false); for (got) |task| try T.expect(task.state == .wait and task.why == .hours); }
test "sent is done; a half sent group resumes past caps; another post waits for the gap and caps" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const alo = aren.allocator(); var sto = try sent.Sent.open(T.allocator, ":memory:", 100); defer sto.close(); try sto.add("p1", "A", "f:1", "sent", NOON - 60000); try sto.add("p1", "A", "text", "sent", NOON - 50000); try sto.add("p1", "B", "f:1", "sent", NOON - 40000); try sto.add("p0", "C", "text", "sent", NOON - 60000);
const got = try run(alo, .{ .post_cap_dayz = 1 }, &sto, NOON, false); try T.expect(got[0].state == .done); try T.expect(got[1].state == .send and got[1].items.len == 1); try T.expect(got[2].why == .gap);
const later = try run(alo, .{ .post_cap_dayz = 3 }, &sto, NOON + 3 * 3600000, false); try T.expect(later[2].why == .part_cap);
const capd = try run(alo, .{ .grou_cap_dayz = 1 }, &sto, NOON + 3 * 3600000, false); try T.expect(capd[2].why == .grou_cap); }
test "--again repeats only what is older than the gap" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); var sto = try sent.Sent.open(T.allocator, ":memory:", 100); defer sto.close(); try sto.add("p1", "A", "f:1", "sent", NOON - 3 * 3600000); try sto.add("p1", "A", "text", "sent", NOON - 3 * 3600000); try sto.add("p1", "B", "f:1", "sent", NOON - 60000); try sto.add("p1", "B", "text", "sent", NOON - 60000); const got = try run(aren.allocator(), .{}, &sto, NOON, true); try T.expect(got[0].state == .send and got[0].items.len == 2); try T.expect(got[1].state == .done); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
