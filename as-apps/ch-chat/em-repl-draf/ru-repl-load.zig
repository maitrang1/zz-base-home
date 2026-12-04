// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Item intake for one item or a JSONL file: all-or-nothing, safe to repeat
// Flo: split lines > parse + check each > same id twice must match (file and db; a purged row compares without its text) else Clash > insert new ones as state new with a due time
// I/O: Dbzz + lines (caller) > Plan (new lines, repeat count); inserts only in apply
// ===================================================================
const std = @import("std"); const sqli = @import("st-repl-sqli.zig"); const itst = @import("st-repl-item.zig"); const vali = @import("ru-repl-vali.zig"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
pub const Plan = struct { newz: []const vali.Line, repe: usize };
fn rowzLine(oldz: itst.Item, line: vali.Line) vali.Line { const purg = oldz.purz != 0; return .{ .evid = oldz.evid, .kind = oldz.kind, .chan = oldz.chan, .cid = oldz.cidz, .text = if (purg) line.text else oldz.text, .star = @intCast(oldz.star), .ctx = if (purg) line.ctx else oldz.ctxz, .at = oldz.timz }; }
fn clash(evid: []const u8) error{Clash} { logz.logz("load", .erro, "event id reused with different data", evid, "use a new event id, or send the same item again"); return error.Clash; }
fn lineBad(allo: std.mem.Allocator, numz: usize, err3: anyerror) anyerror { logz.logz("load", .erro, "bad line in the file", std.fmt.allocPrint(allo, "line {d}: {s}", .{ numz, @errorName(err3) }) catch "line ?", "fix that line; nothing was written"); return err3; }
pub fn fileRead(allo: std.mem.Allocator, conf: cfgz.Conf, byte: []const u8, nowz: i64) ![]vali.Line { var outp: std.ArrayList(vali.Line) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); var numz: usize = 0; while (iter.next()) |raw| { numz += 1; const text = std.mem.trim(u8, raw, " \t\r"); if (text.len == 0) continue; const line = vali.linePars(allo, text) catch |err3| return lineBad(allo, numz, err3); vali.lineChek(conf, line, nowz) catch |err3| return lineBad(allo, numz, err3); try outp.append(allo, line); } return outp.items; }
pub fn plan(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, lines: []const vali.Line) !Plan { var seen = std.StringHashMap(vali.Line).init(allo); var newz: std.ArrayList(vali.Line) = .empty; var repe: usize = 0;
for (lines) |line| { if (seen.get(line.evid)) |prev| { if (!vali.sameLine(prev, line)) return clash(line.evid); repe += 1; continue; } try seen.put(line.evid, line);
if (try itst.findEvid(dbzz, allo, line.evid)) |oldz| { if (!vali.sameLine(rowzLine(oldz, line), line)) return clash(line.evid); repe += 1; continue; }
try newz.append(allo, line); } return .{ .newz = newz.items, .repe = repe }; }
pub fn apply(dbzz: *sqli.Dbzz, conf: cfgz.Conf, newz: []const vali.Line, runz: []const u8, cret: i64) !void { for (newz) |line| try itst.insert(dbzz, .{ .evid = line.evid, .kind = line.kind, .chan = line.chan, .cidz = line.cid, .text = line.text, .star = line.star, .ctxz = line.ctx, .timz = line.at, .duez = vali.duezOf(conf, line.kind, line.at), .runz = runz, .cret = cret }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
