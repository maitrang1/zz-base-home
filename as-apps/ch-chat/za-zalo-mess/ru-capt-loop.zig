// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Live capture, backfill and the watch loop
// Flo: list convs > fetch newest page where count changed > store > seal > jittered wait | backfill pages older local history per conv
// I/O: Sess + Stor + Dirs + Conf (caller) > Check counts, Fill counts, Watch result; reads Zalo's local data only, no clicks
// ===================================================================
const std = @import("std"); const sess = @import("ru-sess-main.zig"); const brid = @import("ru-page-brid.zig"); const st = @import("st-mess-data.zig"); const seal = @import("ru-seal-segm.zig"); const lock = @import("ru-lock-main.zig"); const dirz = @import("cf-dirs-main.zig"); const logz = @import("lo-logz-line.zig"); const names = @import("st-mess-name.zig");
const CF = .{ .secz = 1000, .minz = 60000, .swep = "swep" };
pub const Check = struct { convs: u32 = 0, fresh: u32 = 0, newm: u32 = 0, edit: u32 = 0 };
pub const Fill = struct { convs: u32 = 0, newm: u32 = 0, done: u32 = 0 };
pub const Why = enum { limit, deadline, stopped, failed };
pub const Watch = struct { checks: u32 = 0, newm: u32 = 0, files: u32 = 0, why: Why = .limit };
pub fn nowMs(iozz: std.Io) i64 { return @intCast(std.Io.Clock.real.now(iozz).toMilliseconds()); }
pub fn rndRange(iozz: std.Io, lov: u32, hiv: u32) u32 { var byt: [4]u8 = undefined; iozz.random(&byt); const rnd = std.mem.readInt(u32, &byt, .little); return lov + rnd % (hiv - lov + 1); }
fn keep(sto: *st.Stor, recs: []const brid.Rec, nowz: i64, chk: *Check) !void { try sto.begin(); errdefer sto.rollback(); for (recs) |rec| { switch (try sto.msgAdd(rec, nowz)) { .new => chk.newm += 1, .edit => chk.edit += 1, .same => {} } } try sto.commit(); }
pub fn checkOnce(ses: *sess.Sess, sto: *st.Stor, aren: std.mem.Allocator, nowz: i64) !Check { var chk: Check = .{}; sto.nedt = 0; sto.nmax = ses.cfg.name_edit_maxz; const convs = try brid.convList(aren, ses.conn); chk.convs = @intCast(convs.len); var budg: u32 = ses.cfg.fill_conv_maxz;
for (convs) |cnv| { const prev = try sto.convNum(cnv.id); const changed = prev == null or prev.? != cnv.num; if (!changed) continue; if (prev == null) { if (budg == 0) continue; budg -= 1; } const recs = try brid.recNewest(aren, ses.conn, cnv.id, nowz, ses.cfg.msgs_page_maxz); try keep(sto, recs, nowz, &chk); try sto.convSet(cnv.id, cnv.name, cnv.grp, cnv.num, nowz); chk.fresh += 1; }
if (convs.len > 0) { const swp = std.fmt.parseInt(usize, try sto.metGet(aren, CF.swep), 10) catch 0; const pick = convs[swp % convs.len]; const recs = try brid.recNewest(aren, ses.conn, pick.id, nowz, ses.cfg.msgs_page_maxz); try keep(sto, recs, nowz, &chk); try sto.metSet(CF.swep, try std.fmt.allocPrint(aren, "{d}", .{swp + 1})); }
try names.thrNames(sto, convs); try names.thrFill(sto); return chk; }
fn fillKey(aren: std.mem.Allocator, thre: []const u8) ![]const u8 { return std.fmt.allocPrint(aren, "fill:{s}", .{thre}); }
pub fn backfill(ses: *sess.Sess, sto: *st.Stor, aren: std.mem.Allocator, days: u32, redo: bool, nowz: i64) !Fill { var out: Fill = .{}; sto.nedt = 0; sto.nmax = ses.cfg.name_edit_maxz; const convs = try brid.convList(aren, ses.conn); const cut: i64 = if (days == 0) 0 else nowz - @as(i64, days) * 86400000; var budg: u32 = ses.cfg.fill_conv_maxz;
for (convs) |cnv| { if (budg == 0) break; const key = try fillKey(aren, cnv.id); if (!redo and std.mem.eql(u8, try sto.metGet(aren, key), "done")) continue; budg -= 1; out.convs += 1; var chk: Check = .{}; var got: u32 = 0; var cur: ?brid.Rec = if (redo) null else try sto.oldest(aren, cnv.id); var ended = false;
while (got < ses.cfg.fill_page_maxz) { const page = if (cur) |old| try brid.recBefore(aren, ses.conn, cnv.id, old, ses.cfg.msgs_page_maxz) else try brid.recNewest(aren, ses.conn, cnv.id, nowz, ses.cfg.msgs_page_maxz); if (page.len == 0) { ended = true; break; } try keep(sto, page, nowz, &chk); got += @intCast(page.len); cur = page[0]; if (cut > 0 and page[0].tsms < cut) { ended = true; break; } if (page.len < ses.cfg.msgs_page_maxz) { ended = true; break; } }
try sto.convSet(cnv.id, cnv.name, cnv.grp, cnv.num, nowz); out.newm += chk.newm; if (ended and days == 0) { try sto.metSet(key, "done"); out.done += 1; } std.Io.sleep(ses.iozz, .fromMilliseconds(@as(i64, rndRange(ses.iozz, ses.cfg.fill_gaps_secs[0], ses.cfg.fill_gaps_secs[1])) * CF.secz), .awake) catch {}; }
try names.thrNames(sto, convs); try names.thrFill(sto); return out; }
pub fn watch(ses: *sess.Sess, sto: *st.Stor, dirs: dirz.Dirs, max_checks: u32) !Watch { var res: Watch = .{}; const t0 = nowMs(ses.iozz); const dead: i64 = @as(i64, ses.cfg.chek_deadl_mins) * CF.minz; const stale: i64 = @as(i64, ses.cfg.chek_gaps_secs[1]) * 3 * CF.secz + CF.minz; var fails: u32 = 0;
var aren0 = std.heap.ArenaAllocator.init(ses.gpaz); defer aren0.deinit(); try lock.take(aren0.allocator(), ses.iozz, dirs.lock, t0, stale); defer lock.drop(ses.iozz, dirs.lock); try lock.flagSet(ses.iozz, dirs.stop, false);
while (true) { var aren = std.heap.ArenaAllocator.init(ses.gpaz); defer aren.deinit(); const nowz = nowMs(ses.iozz); lock.touch(ses.iozz, dirs.lock, nowz);
if (lock.flagOn(aren.allocator(), ses.iozz, dirs.stop)) { res.why = .stopped; return res; } if (dead > 0 and nowz - t0 >= dead) { res.why = .deadline; return res; }
try ses.ensure(aren.allocator(), 0); const chk = checkOnce(ses, sto, aren.allocator(), nowz) catch |err| blk: { fails += 1; logz.logz("watc", .warn, "check failed", @errorName(err), "retry next round"); if (fails >= ses.cfg.fail_strk_maxz) { res.why = .failed; return err; } break :blk Check{}; };
if (chk.convs > 0) fails = 0; res.checks += 1; res.newm += chk.newm; const sl = seal.sealAll(ses.gpaz, ses.iozz, sto, ses.cfg, dirs.ndjs, nowz, false) catch |err| blk2: { logz.logz("seal", .warn, "seal failed", @errorName(err), "retry next round"); break :blk2 seal.Seal{}; }; res.files += sl.files;
if (max_checks > 0 and res.checks >= max_checks) { res.why = .limit; return res; } std.Io.sleep(ses.iozz, .fromMilliseconds(@as(i64, rndRange(ses.iozz, ses.cfg.chek_gaps_secs[0], ses.cfg.chek_gaps_secs[1])) * CF.secz), .awake) catch {}; } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
