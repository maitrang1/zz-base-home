// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Apply pay-link events to orders: state machine, money check, outbox text
// Flo: read JSONL > per event: repeat or clash > find order (ref or payOS code) > check the state move > save order + event + outbox row with chat text
// I/O: checked Lines + open Dbzz in a transaction (caller) > Sumz counts; rows in even, ordr, ntfy
// ===================================================================
const std = @import("std"); const sqli = @import("st-link-sqli.zig"); const evst = @import("st-link-even.zig"); const rows = @import("st-link-ordr.zig"); const ntfy = @import("st-link-ntfy.zig"); const vali = @import("ru-link-vali.zig"); const text = @import("ru-link-text.zig"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .file = 1048576 };
pub const Resu = struct { stat: []const u8, ordr: []const u8, text: []const u8 = "" };
pub const Sumz = struct { resu: []const Resu, done: usize = 0, misz: usize = 0, repe: usize = 0 };
fn eq(left: []const u8, righ: []const u8) bool { return std.mem.eql(u8, left, righ); }
fn inzz(stat: []const u8, lisz: []const []const u8) bool { for (lisz) |item| if (eq(item, stat)) return true; return false; }
fn clash(evid: []const u8) error{Clash} { logz.logz("even", .erro, "event id reused with different data", evid, "use a new event id, or send the same event again"); return error.Clash; }
fn badStat(allo: std.mem.Allocator, line: vali.Line, have: []const u8, ordr: []const u8) error{BadStat} { logz.logz("even", .erro, "event does not fit the order state", std.fmt.allocPrint(allo, "{s} on {s} order {s}", .{ line.kind, have, ordr }) catch line.kind, "check the order with show"); return error.BadStat; }
fn findOrdr(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, line: vali.Line) !?rows.Ordr { if (line.ord.len > 0) { const have = try rows.byOrdr(dbzz, allo, line.ord) orelse return null; if (!eq(line.kind, "link") and line.code != 0 and have.code != line.code) return error.BadCode; return have; } return rows.byCode(dbzz, allo, line.code); }
fn moveTo(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, line: vali.Line, have: ?rows.Ordr) !rows.Ordr { const stat = if (have) |ordr| ordr.stat else "none"; const name = if (have) |ordr| ordr.ordr else line.ord;
if (eq(line.kind, "ask")) { if (have != null and !inzz(stat, &.{ "canc", "expd" })) return badStat(allo, line, stat, name); return .{ .ordr = line.ord, .chan = line.chan, .cidz = line.cid, .stat = "want", .amnt = line.amnt, .dscr = line.desc, .sinz = line.at, .roun = if (have) |ordr| ordr.roun + 1 else 1 }; }
var ordr = have orelse { logz.logz("even", .erro, "order not found", if (line.ord.len > 0) line.ord else "by payOS code", "send ask first, or check the code"); return error.NotFound; };
if (eq(line.kind, "link")) { if (!eq(stat, "want")) return badStat(allo, line, stat, name); if (try evst.codeSeen(dbzz, line.code)) return error.CodeUsed; ordr.stat = "link"; ordr.urlz = line.url; ordr.code = line.code; ordr.expi = line.expi; }
else if (eq(line.kind, "paid")) { if (!inzz(stat, &.{ "link", "canc", "expd" }) or ordr.code == 0) return badStat(allo, line, stat, name); ordr.paid = line.amnt; ordr.stat = if (line.amnt == ordr.amnt) "paid" else "misz"; }
else if (eq(line.kind, "canc")) { if (!inzz(stat, &.{ "want", "link" })) return badStat(allo, line, stat, name); ordr.stat = "canc"; }
else { if (!eq(stat, "link")) return badStat(allo, line, stat, name); ordr.stat = "expd"; }
ordr.sinz = line.at; return ordr; }
pub fn applyLine(allo: std.mem.Allocator, conf: cfgz.Conf, dbzz: *sqli.Dbzz, line: vali.Line, runz: []const u8, cret: i64) !Resu { const hash = try vali.lineHash(allo, line); if (try evst.findEvid(dbzz, allo, line.evid)) |oldz| { if (!eq(oldz.hash, hash)) return clash(line.evid); return .{ .stat = "repeat", .ordr = oldz.ordr }; }
const have = try findOrdr(allo, dbzz, line); const ordr = try moveTo(allo, dbzz, line, have); try rows.save(dbzz, ordr); const amnt = if (eq(ordr.stat, "paid")) ordr.paid else ordr.amnt; const word = if (eq(ordr.stat, "misz")) "" else try text.textFor(allo, conf, ordr.stat, ordr.ordr, amnt, ordr.urlz);
try evst.insert(dbzz, .{ .evid = line.evid, .kind = line.kind, .ordr = ordr.ordr, .amnt = line.amnt, .urlz = line.url, .code = if (line.code != 0) line.code else ordr.code, .timz = line.at, .hash = hash, .stat = ordr.stat, .runz = runz, .cret = cret }); try ntfy.insert(dbzz, .{ .kind = ordr.stat, .ordr = ordr.ordr, .chan = ordr.chan, .cidz = ordr.cidz, .amnt = ordr.amnt, .paid = ordr.paid, .urlz = ordr.urlz, .text = word, .timz = line.at, .runz = runz }); return .{ .stat = ordr.stat, .ordr = ordr.ordr, .text = word }; }
pub fn applyAll(allo: std.mem.Allocator, conf: cfgz.Conf, dbzz: *sqli.Dbzz, lines: []const vali.Line, runz: []const u8, cret: i64) !Sumz { var outp: std.ArrayList(Resu) = .empty; var sumz: Sumz = .{ .resu = &.{} }; for (lines, 1..) |line, numz| { const resu = applyLine(allo, conf, dbzz, line, runz, cret) catch |err3| return lineBad(allo, "event", numz, err3); try outp.append(allo, resu); if (eq(resu.stat, "repeat")) sumz.repe += 1 else if (eq(resu.stat, "misz")) sumz.misz += 1 else sumz.done += 1; } sumz.resu = outp.items; return sumz; }
fn lineBad(allo: std.mem.Allocator, what: []const u8, numz: usize, err3: anyerror) anyerror { logz.logz("load", .erro, "bad event", std.fmt.allocPrint(allo, "{s} {d}: {s}", .{ what, numz, @errorName(err3) }) catch "event ?", "fix that event; nothing was written"); return err3; }
pub fn fileRead(allo: std.mem.Allocator, conf: cfgz.Conf, byte: []const u8, nowz: i64) ![]vali.Line { var outp: std.ArrayList(vali.Line) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); var numz: usize = 0; while (iter.next()) |raw| { numz += 1; const body = std.mem.trim(u8, raw, " \t\r"); if (body.len == 0) continue; const line = vali.linePars(allo, body) catch |err3| return lineBad(allo, "line", numz, err3); vali.lineChek(conf, line, nowz) catch |err3| return lineBad(allo, "line", numz, err3); try outp.append(allo, line); } return outp.items; }
pub fn fileMaxz() usize { return CF.file; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
