// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared fixture for the AI audit tests: fake AI, scratch cars DB rows, count helpers
// Flo: fake AI keeps the prompt and a canned answer > add rules rows like sync does > run reviRun > read counts
// I/O: scratch DB under .zig-cache/tmp only; the fake AI never leaves the process
// Run: used by ru-revi-main-test.zig and te-revi-main-test.zig
// ===================================================================
const std = @import("std"); const rm = @import("ru-revi-main.zig"); const clea = @import("st-clea-sqli.zig"); const ex = @import("ru-extr-main.zig"); const cl = @import("ru-revi-call.zig"); const cfgz = @import("cf-conf-load.zig"); pub const T = std.testing;
pub const allo = T.allocator;
pub var g_resp: []const u8 = ""; pub var g_calls: u32 = 0; pub var g_fail: bool = false; pub var g_pbuf: [16384]u8 = undefined; pub var g_plen: usize = 0;
pub fn fake(aa: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, cwd: []const u8, prom: []const u8) anyerror!cl.Answer { _ = aa; _ = iozz; _ = conf; _ = cwd; g_calls += 1; g_plen = @min(prom.len, g_pbuf.len); @memcpy(g_pbuf[0..g_plen], prom[0..g_plen]); if (g_fail) return error.AiFail; return .{ .text = g_resp, .cost_u = 5000, .tool = "fake" }; }
pub fn reset(resp: []const u8) void { g_resp = resp; g_calls = 0; g_fail = false; g_plen = 0; }
pub const NOW: i64 = 1800000000000;
pub fn pathOf(tmpz: *std.testing.TmpDir, name: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, ".zig-cache/tmp/{s}/{s}", .{ tmpz.sub_path, name }, 0); }
pub fn add(out: *clea.Out, mess: []const u8, rowi: i64, text: []const u8) !void { const row: clea.Row = .{ .acct = "a1", .thre = "t1", .mess = mess, .rowi = rowi, .vers = "add", .from_iden = "u1", .from_name = "S", .time_sent = 1, .kind = "text", .text = text, .chgd = false }; try out.upsert(row); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); try out.extrUp(row, try ex.extrRun(ar.allocator(), text)); }
pub fn conf0() cfgz.Conf { var conf: cfgz.Conf = .{}; conf.revi_enab = true; return conf; }
pub fn run(out: *clea.Out, conf: cfgz.Conf, live: bool, now: i64) !rm.Rep { return rm.reviRun(.{ .allo = allo, .iozz = T.io, .out = out, .outz = "scratch.db", .conf = conf, .live = live, .now_ms = now, .cwd = ".", .ask = &fake }); }
pub fn one(out: *clea.Out, sqlz: [:0]const u8, buf: []u8) ![]const u8 { var sel = try out.dbzz.prep(sqlz); defer sel.fini(); if (!try sel.step()) return "-"; const txt = sel.colText(0); @memcpy(buf[0..txt.len], txt); return buf[0..txt.len]; }
pub fn cnt(out: *clea.Out, tbl: [:0]const u8) !i64 { var buf: [96]u8 = undefined; const sqlz = try std.mem.printSentinel(&buf, "SELECT COUNT(*) FROM {s};", .{tbl}, 0); var sel = try out.dbzz.prep(sqlz); defer sel.fini(); _ = try sel.step(); return sel.colInt(0); }
pub const P1 = "Xe dep 750tr ban gap";
pub const A1 =
\\{"rows":[{"id":1,"picks":[{"field":"pric_publ","quote":"750tr"}]}]}
;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
