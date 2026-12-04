// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Handoff event intake for one event or a JSONL file: all-or-nothing, safe to repeat
// Flo: split lines > parse + check each > same id twice must match (file and db) else Clash > state transition must fit the ticket's current state > insert new ones > rebuild each touched ticket > notify
// I/O: Dbzz + lines (caller) > Plan (new lines, repeat count, chat count); inserts + notify rows only in apply
// ===================================================================
const std = @import("std"); const sqli = @import("st-hand-sqli.zig"); const evst = @import("st-hand-even.zig"); const ntfy = @import("st-hand-ntfy.zig"); const vali = @import("ru-hand-vali.zig"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
pub const Plan = struct { newz: []const vali.Line, repe: usize, chat: usize };
fn rowzLine(oldz: evst.Even) vali.Line { return .{ .evid = oldz.evid, .chan = oldz.chan, .cid = oldz.cidz, .kind = oldz.kind, .owner = oldz.ownr, .reason = oldz.rsnz, .ctx = oldz.ctxz, .at = oldz.timz }; }
fn clash(evid: []const u8) error{Clash} { logz.logz("load", .erro, "event id reused with different data", evid, "use a new event id, or send the same event again"); return error.Clash; }
fn fitsStat(stat: []const u8, kind: []const u8) bool { if (std.mem.eql(u8, kind, "hand")) return std.mem.eql(u8, stat, "none") or std.mem.eql(u8, stat, "done"); if (std.mem.eql(u8, kind, "take")) return std.mem.eql(u8, stat, "open"); if (std.mem.eql(u8, kind, "done")) return std.mem.eql(u8, stat, "take"); if (std.mem.eql(u8, kind, "back")) return std.mem.eql(u8, stat, "open") or std.mem.eql(u8, stat, "take"); return false; }
pub fn fileRead(allo: std.mem.Allocator, conf: cfgz.Conf, byte: []const u8, nowz: i64) ![]vali.Line { var outp: std.ArrayList(vali.Line) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); var numz: usize = 0; while (iter.next()) |raw| { numz += 1; const text = std.mem.trim(u8, raw, " \t\r"); if (text.len == 0) continue; const line = vali.linePars(allo, text) catch |err3| return lineBad(allo, numz, err3); vali.lineChek(conf, line, nowz) catch |err3| return lineBad(allo, numz, err3); try outp.append(allo, line); } return outp.items; }
fn lineBad(allo: std.mem.Allocator, numz: usize, err3: anyerror) anyerror { logz.logz("load", .erro, "bad line in the file", std.fmt.allocPrint(allo, "line {d}: {s}", .{ numz, @errorName(err3) }) catch "line ?", "fix that line; nothing was written"); return err3; }
pub fn chatKeyz(allo: std.mem.Allocator, chan: []const u8, cidz: []const u8) ![]u8 { return std.fmt.allocPrint(allo, "{s}|{s}", .{ chan, cidz }); }
pub fn kindStat(kind: []const u8) []const u8 { if (std.mem.eql(u8, kind, "hand")) return "open"; if (std.mem.eql(u8, kind, "take")) return "take"; if (std.mem.eql(u8, kind, "done")) return "done"; return "none"; }
pub fn plan(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, lines: []const vali.Line) !Plan { var seen = std.StringHashMap(vali.Line).init(allo); var chas = std.StringHashMap(void).init(allo); var proj = std.StringHashMap([]const u8).init(allo); var newz: std.ArrayList(vali.Line) = .empty; var repe: usize = 0;
for (lines) |line| { if (seen.get(line.evid)) |prev| { if (!vali.sameLine(prev, line)) return clash(line.evid); repe += 1; continue; } try seen.put(line.evid, line);
if (try evst.findEvid(dbzz, allo, line.evid)) |oldz| { if (!vali.sameLine(rowzLine(oldz), line)) return clash(line.evid); repe += 1; continue; }
const keyz = try chatKeyz(allo, line.chan, line.cid); const stat = if (proj.get(keyz)) |cur| cur else blkz: { const hand = try evst.handGet(dbzz, allo, line.chan, line.cid); break :blkz if (hand) |row| row.stat else "none"; }; if (!fitsStat(stat, line.kind)) return error.BadStat; try proj.put(keyz, kindStat(line.kind));
try newz.append(allo, line); try chas.put(keyz, {}); } return .{ .newz = newz.items, .repe = repe, .chat = chas.count() }; }
pub fn apply(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, newz: []const vali.Line, runz: []const u8, cret: i64) !void { var chas: std.array_hash_map.String(void) = .empty; for (newz) |line| { try evst.insert(dbzz, .{ .seqz = 0, .evid = line.evid, .chan = line.chan, .cidz = line.cid, .kind = line.kind, .ownr = line.owner, .rsnz = line.reason, .ctxz = line.ctx, .timz = line.at, .runz = runz, .cret = cret }); try chas.put(allo, try chatKeyz(allo, line.chan, line.cid), {});
try ntfy.insert(dbzz, .{ .seqz = 0, .chan = line.chan, .cidz = line.cid, .stat = kindStat(line.kind), .ownr = line.owner, .rsnz = line.reason, .timz = line.at, .runz = runz }); }
for (chas.keys()) |keyz| { const pipz = std.mem.indexOfScalar(u8, keyz, '|') orelse continue; try evst.handSync(dbzz, allo, keyz[0..pipz], keyz[pipz + 1 ..]); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
