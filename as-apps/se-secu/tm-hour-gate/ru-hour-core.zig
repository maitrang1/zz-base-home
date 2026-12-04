// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Hour-gate core: parse ledger rows, check a channel's send-hours window, count a rolling-window frequency cap
// Flo: rowOf/rowsAll parse ndjson, seq must equal line number > hourOkay checks local hour against a (wrap-safe) window > capCount counts this contact's marks in the window > chekOf combines both into one verdict
// I/O: config Chan + ledger bytes + now (caller) > Verd (pure, no I/O)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const Row = struct { seq: u64, ts_ms: i64, run: []const u8, cont: []const u8, chan: []const u8 };
pub const Vcod = enum { allowed, outside_hours, cap_hit };
pub const Verd = struct { code: Vcod, coun: u32 = 0, capz: u32 = 0 };
const DAYZ: i64 = 86400000;
pub fn rowOf(allo: std.mem.Allocator, line: []const u8) !Row { return std.json.parseFromSliceLeaky(Row, allo, line, .{ .allocate = .alloc_always }) catch error.LedgerBad; }
pub fn rowzMake(allo: std.mem.Allocator, row: Row) ![]const u8 { const jsnz = try std.json.Stringify.valueAlloc(allo, row, .{}); return std.fmt.allocPrint(allo, "{s}\n", .{jsnz}); }
pub fn rowsAll(allo: std.mem.Allocator, byte: []const u8) ![]const Row { var outz: std.ArrayList(Row) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); var seq: u64 = 0; while (iter.next()) |raw| { const line = std.mem.trim(u8, raw, " \t\r"); if (line.len == 0) continue; seq += 1; const row = try rowOf(allo, line); if (row.seq != seq) return error.LedgerBad; try outz.append(allo, row); } return outz.items; }
pub fn hourOkay(open_hour: u8, close_hour: u8, hour: u8) bool { if (open_hour == close_hour) return true; if (open_hour < close_hour) return hour >= open_hour and hour < close_hour; return hour >= open_hour or hour < close_hour; }
pub fn localHour(now_ms: i64, tzof_mins: i32) u8 { const shift: i64 = now_ms + @as(i64, tzof_mins) * 60000; const dayms: i64 = @mod(shift, DAYZ); const secs: i64 = @divFloor(dayms, 1000); const hour: i64 = @divFloor(secs, 3600); return @intCast(@mod(hour, 24)); }
pub fn capCount(rows: []const Row, cont: []const u8, chan: []const u8, now_ms: i64, cap_dayz: u32) u32 { const windowMs: i64 = @as(i64, cap_dayz) * DAYZ; var coun: u32 = 0; for (rows) |row| { if (!std.mem.eql(u8, row.cont, cont) or !std.mem.eql(u8, row.chan, chan)) continue; const age = now_ms - row.ts_ms; if (age < 0 or age >= windowMs) continue; coun += 1; } return coun; }
pub fn chekOf(chan: cfgz.Chan, rows: []const Row, cont: []const u8, now_ms: i64) Verd { const hour = localHour(now_ms, chan.tzof_mins); if (!hourOkay(chan.open_hour, chan.close_hour, hour)) return .{ .code = .outside_hours }; const coun = capCount(rows, cont, chan.chan_name, now_ms, chan.cap_dayz); if (coun >= chan.cap_count) return .{ .code = .cap_hit, .coun = coun, .capz = chan.cap_count }; return .{ .code = .allowed, .coun = coun, .capz = chan.cap_count }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
