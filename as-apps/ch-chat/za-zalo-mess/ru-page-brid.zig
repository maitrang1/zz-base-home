// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Run the data-layer scripts in the Zalo page, parse results
// Flo: wrap js file text as a call > evaluate (await) > parse JSON into typed rows
// I/O: Conn + args (caller) > Init, Conv list, Rec list (oldest first), Prob; errors NoBridge BadRecord CdpError
// ===================================================================
const std = @import("std"); const cdp = @import("nt-cdpz-sock.zig"); const ev = @import("nt-page-eval.zig");
const CF = .{ .newm = "99999999999999999", .aheadms = 172800000, .calz = 30000 };
const JS_INIT = @embedFile("js-brid-init.js"); const JS_CONV = @embedFile("js-brid-conv.js"); const JS_MESG = @embedFile("js-brid-mesg.js"); const JS_PROB = @embedFile("js-brid-prob.js"); const JS_SHAP = @embedFile("js-brid-shap.js");
pub const Medi = struct { seqn: i64 = 0, urlz: []const u8 = "", thum: []const u8 = "", name: []const u8 = "", size: i64 = 0, mime: []const u8 = "", dura: i64 = 0 };
pub const Rec = struct { thre: []const u8 = "", idzz: []const u8 = "", frmz: []const u8 = "", name: []const u8 = "", tsms: i64 = 0, kind: []const u8 = "text", text: []const u8 = "", quot: []const u8 = "", medi: []const Medi = &.{} };
pub const Conv = struct { id: []const u8 = "", grp: bool = false, num: i64 = 0, name: []const u8 = "" };
pub const Init = struct { ok: bool = false, miss: []const []const u8 = &.{} };
pub const Prob = struct { url: []const u8 = "", ttl: []const u8 = "", dbs: []const []const u8 = &.{}, hit: []const u8 = "", qr: bool = false };
const Jopt = std.json.ParseOptions{ .ignore_unknown_fields = true, .allocate = .alloc_always };
fn callNone(aren: std.mem.Allocator, conn: *cdp.Conn, js: []const u8) ![]const u8 { const src = try std.fmt.allocPrint(aren, "({s}\n)()", .{js}); return ev.evalStr(aren, conn, src, CF.calz); }
pub fn bridgeInit(aren: std.mem.Allocator, conn: *cdp.Conn) !Init { const txt = try callNone(aren, conn, JS_INIT); return std.json.parseFromSliceLeaky(Init, aren, txt, Jopt) catch return error.BadRecord; }
pub fn convList(aren: std.mem.Allocator, conn: *cdp.Conn) ![]Conv { const txt = try callNone(aren, conn, JS_CONV); return std.json.parseFromSliceLeaky([]Conv, aren, txt, Jopt) catch return error.BadRecord; }
pub fn recFetch(aren: std.mem.Allocator, conn: *cdp.Conn, conv: []const u8, mid: []const u8, dttm: []const u8, cnt: u32) ![]Rec { const src = try std.fmt.allocPrint(aren, "({s}\n)({s},{s},{s},{d})", .{ JS_MESG, try ev.quoted(aren, conv), try ev.quoted(aren, mid), try ev.quoted(aren, dttm), cnt }); const txt = try ev.evalStr(aren, conn, src, CF.calz); return std.json.parseFromSliceLeaky([]Rec, aren, txt, Jopt) catch return error.BadRecord; }
pub fn recNewest(aren: std.mem.Allocator, conn: *cdp.Conn, conv: []const u8, nowms: i64, cnt: u32) ![]Rec { const dtt = try std.fmt.allocPrint(aren, "{d}", .{nowms + CF.aheadms}); return recFetch(aren, conn, conv, CF.newm, dtt, cnt); }
pub fn recBefore(aren: std.mem.Allocator, conn: *cdp.Conn, conv: []const u8, oldest: Rec, cnt: u32) ![]Rec { const dtt = try std.fmt.allocPrint(aren, "{d}", .{oldest.tsms}); return recFetch(aren, conn, conv, oldest.idzz, dtt, cnt); }
pub fn pageProbe(aren: std.mem.Allocator, conn: *cdp.Conn, words: []const []const u8) !Prob { const arg = try std.json.Stringify.valueAlloc(aren, words, .{}); const src = try std.fmt.allocPrint(aren, "({s}\n)({s})", .{ JS_PROB, arg }); const txt = try ev.evalStr(aren, conn, src, CF.calz); return std.json.parseFromSliceLeaky(Prob, aren, txt, Jopt) catch return error.BadRecord; }
pub fn shapeDump(aren: std.mem.Allocator, conn: *cdp.Conn, maxc: u32, budg: u32) ![]const u8 { const src = try std.fmt.allocPrint(aren, "({s}\n)({d},{d})", .{ JS_SHAP, maxc, budg }); return ev.evalStr(aren, conn, src, budg + 20000); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
