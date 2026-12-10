// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Catching up after the PC was off (D16): the catch-up window and the wait for Zalo's page to finish syncing
// Flo: no check for 15 min = pause > window kept in metz as "from|until" > while open every chat is read back to `from` | settle: poll the chat counts until they stop changing
// I/O: store + conf + session (caller) > Win {on, from}; reads Zalo's local data only, no clicks
// ===================================================================
const std = @import("std"); const sess = @import("ru-sess-main.zig"); const brid = @import("ru-page-brid.zig"); const st = @import("st-mess-data.zig");
const CF = .{ .pausems = 900000, .minz = 60000, .hourms = 3600000, .pollms = 1000, .secz = 1000, .key = "catch", .run = "last_run", .okz = "last_ok" };
pub const Win = struct { on: bool = false, from: i64 = 0 };
const Seen = struct { pause: bool = false, lok: i64 = 0, from: i64 = 0, til: i64 = 0 };
fn num(text: []const u8) i64 { return std.fmt.parseInt(i64, text, 10) catch 0; }
fn seen(sto: *st.Stor, aren: std.mem.Allocator, nowz: i64) !Seen { const lok = num(try sto.metGet(aren, CF.okz)); const run = num(try sto.metGet(aren, CF.run)); const last = if (run > 0) run else lok; var out: Seen = .{ .pause = last > 0 and nowz - last > CF.pausems, .lok = if (lok > 0) lok else last }; const raw = try sto.metGet(aren, CF.key); if (std.mem.indexOfScalar(u8, raw, '|')) |bar| { out.from = num(raw[0..bar]); out.til = num(raw[bar + 1 ..]); } return out; }
// true while a catch-up is due or running; changes nothing
pub fn catching(sto: *st.Stor, aren: std.mem.Allocator, nowz: i64) !bool { const was = try seen(sto, aren, nowz); return was.pause or nowz < was.til; }
// opens (after a pause) or keeps the window; `from` = the last complete check before the pause minus `late` hours
pub fn window(sto: *st.Stor, aren: std.mem.Allocator, nowz: i64, late: u32, hold: u32) !Win { const was = try seen(sto, aren, nowz); const open = nowz < was.til; if (!was.pause) return .{ .on = open, .from = was.from }; var from = was.lok - @as(i64, late) * CF.hourms; if (open) from = @min(from, was.from); try sto.metSet(CF.key, try std.fmt.allocPrint(aren, "{d}|{d}", .{ from, nowz + @as(i64, hold) * CF.minz })); return .{ .on = true, .from = from }; }
pub fn ran(sto: *st.Stor, aren: std.mem.Allocator, nowz: i64) !void { try sto.metSet(CF.run, try std.fmt.allocPrint(aren, "{d}", .{nowz})); }
fn mark(aren: std.mem.Allocator, conn: anytype) u64 { const convs = brid.convList(aren, conn) catch return 0; var sum: u64 = convs.len; for (convs) |cnv| { var hash = std.hash.Wyhash.init(@bitCast(cnv.num)); hash.update(cnv.id); sum +%= hash.final(); } return sum; }
fn msNow(iozz: std.Io) i64 { return @intCast(std.Io.Clock.real.now(iozz).toMilliseconds()); }
// waits until the chat counts have not changed for `calm` seconds (an empty list never counts as calm), `max` seconds at most; calm 0 = no wait
pub fn settle(ses: *sess.Sess, calm: u32, max: u32) !void { if (calm == 0) return; var aren = std.heap.ArenaAllocator.init(ses.gpaz); defer aren.deinit(); var last: u64 = 0; const t0 = msNow(ses.iozz); var since = t0; while (true) { std.Io.sleep(ses.iozz, .fromMilliseconds(CF.pollms), .awake) catch {}; _ = aren.reset(.retain_capacity); const sig = mark(aren.allocator(), ses.conn); const now = msNow(ses.iozz); if (sig == 0 or sig != last) since = now; last = sig; if (now - since >= @as(i64, calm) * CF.secz or now - t0 >= @as(i64, max) * CF.secz) return; } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
