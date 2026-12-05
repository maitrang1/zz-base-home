// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Browser session: launch own Chrome profile, open Zalo, wait for the data layer
// Flo: find exe > launch (absolute profile dir) > page socket > navigate > ensure bridge (retry) or typed error (login, halt, bridge)
// I/O: Conf + profile dir (caller) > Sess with live CDP Conn; stop() closes Chrome
// ===================================================================
const std = @import("std"); const cdp = @import("nt-cdpz-sock.zig"); const brow = @import("nt-brow-laun.zig"); const ev = @import("nt-page-eval.zig"); const brid = @import("ru-page-brid.zig"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .poll = 2000 };
pub const Sess = struct { gpaz: std.mem.Allocator, iozz: std.Io, cfg: cfgz.Conf, bro: brow.Brow, conn: *cdp.Conn,
pub fn open(gpaz: std.mem.Allocator, iozz: std.Io, cfg: cfgz.Conf, prof: []const u8) !Sess { const exe = (try brow.exeFind(gpaz, iozz, cfg.brow_exec_path)) orelse return error.NoBrowser; defer gpaz.free(exe); const mill: u32 = cfg.brow_time_secs * 1000; var bro = brow.launch(gpaz, iozz, exe, prof, cfg.brow_head_mode, .{ .widt = cfg.brow_wind_widt, .high = cfg.brow_wind_high, .scal = cfg.brow_wind_scal, .left = cfg.brow_wind_left }, mill) catch |err| return if (err == error.LaunchTimeout) err else error.BrowFail; errdefer bro.stop(); const path = try brow.pageWs(gpaz, iozz, bro.port, mill); defer gpaz.free(path); const conn = try cdp.connect(gpaz, iozz, bro.port, path, mill); errdefer conn.close(); var aren = std.heap.ArenaAllocator.init(gpaz); defer aren.deinit(); try ev.navigate(aren.allocator(), conn, cfg.zalo_page_urlz, mill); return .{ .gpaz = gpaz, .iozz = iozz, .cfg = cfg, .bro = bro, .conn = conn }; }
pub fn stop(self: *Sess) void { self.conn.close(); self.bro.stop(); }
pub fn ensure(self: *Sess, aren: std.mem.Allocator, wait_ms: u32) !void { var waited: u32 = 0; var last: brid.Init = .{}; while (true) { last = try brid.bridgeInit(aren, self.conn); if (last.ok) return; if (waited >= wait_ms) break; std.Io.sleep(self.iozz, .fromMilliseconds(CF.poll), .awake) catch {}; waited += CF.poll; }
const prb = try brid.pageProbe(aren, self.conn, self.cfg.halt_word_list); if (prb.hit.len > 0) { logz.logz("sess", .erro, "page needs you", prb.hit, "open Zalo by hand and clear it"); return error.Halted; } if (prb.qr) return error.NeedLogin; const miss = try std.mem.join(aren, ",", last.miss); logz.logz("sess", .erro, "data layer missing", miss, "run probe and report the names"); return error.NoBridge; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
