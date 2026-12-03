// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event intake for one event or a JSONL file: all-or-nothing, safe to repeat
// Flo: split lines > parse + check each > same id twice must match (file and db) else Clash > insert new ones > rebuild each touched chat
// I/O: Dbzz + lines (caller) > Plan (new lines, repeat count, chat count); inserts only in apply
// ===================================================================
const std = @import("std"); const sqli = @import("st-tick-sqli.zig"); const evst = @import("st-tick-even.zig"); const vali = @import("ru-tick-vali.zig"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
pub const Plan = struct { newz: []const vali.Line, repe: usize, chat: usize };
fn rowzLine(oldz: evst.Even) vali.Line { return .{ .evid = oldz.evid, .chan = oldz.chan, .cid = oldz.cidz, .kind = oldz.kind, .who = oldz.whoz, .at = oldz.timz }; }
fn clash(evid: []const u8) error{Clash} { logz.logz("load", .erro, "event id reused with different data", evid, "use a new event id, or send the same event again"); return error.Clash; }
pub fn fileRead(allo: std.mem.Allocator, conf: cfgz.Conf, byte: []const u8, nowz: i64) ![]vali.Line { if (byte.len > conf.load_byte_maxz) return error.BadFile; var outp: std.ArrayList(vali.Line) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); var numz: usize = 0; while (iter.next()) |raw| { numz += 1; const text = std.mem.trim(u8, raw, " \t\r"); if (text.len == 0) continue; if (outp.items.len >= conf.load_rows_maxz) return error.BadFile; const line = vali.linePars(allo, text) catch |err3| return lineBad(allo, numz, err3); vali.lineChek(conf, line, nowz) catch |err3| return lineBad(allo, numz, err3); try outp.append(allo, line); } return outp.items; }
fn lineBad(allo: std.mem.Allocator, numz: usize, err3: anyerror) anyerror { logz.logz("load", .erro, "bad line in the file", std.fmt.allocPrint(allo, "line {d}: {s}", .{ numz, @errorName(err3) }) catch "line ?", "fix that line; nothing was written"); return err3; }
pub fn plan(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, lines: []const vali.Line) !Plan { var seen = std.StringHashMap(vali.Line).init(allo); var chas = std.StringHashMap(void).init(allo); var newz: std.ArrayList(vali.Line) = .empty; var repe: usize = 0; for (lines) |line| { if (seen.get(line.evid)) |prev| { if (!vali.sameLine(prev, line)) return clash(line.evid); repe += 1; continue; } try seen.put(line.evid, line);
if (try evst.findEvid(dbzz, allo, line.evid)) |oldz| { if (!vali.sameLine(rowzLine(oldz), line)) return clash(line.evid); repe += 1; continue; } try newz.append(allo, line); try chas.put(try chatKeyz(allo, line.chan, line.cid), {}); } return .{ .newz = newz.items, .repe = repe, .chat = chas.count() }; }
pub fn chatKeyz(allo: std.mem.Allocator, chan: []const u8, cidz: []const u8) ![]u8 { return std.fmt.allocPrint(allo, "{s}|{s}", .{ chan, cidz }); }
pub fn apply(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, conf: cfgz.Conf, newz: []const vali.Line, runz: []const u8, cret: i64) !void { var chas: std.array_hash_map.String(void) = .empty; for (newz) |line| { try evst.insert(dbzz, .{ .seqz = 0, .evid = line.evid, .chan = line.chan, .cidz = line.cid, .kind = line.kind, .whoz = line.who, .timz = line.at, .runz = runz, .cret = cret }); try chas.put(allo, try chatKeyz(allo, line.chan, line.cid), {}); }
for (chas.keys()) |keyz| { const pipz = std.mem.indexOfScalar(u8, keyz, '|') orelse continue; try evst.chatSync(dbzz, keyz[0..pipz], keyz[pipz + 1 ..], conf.bott_stop); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
