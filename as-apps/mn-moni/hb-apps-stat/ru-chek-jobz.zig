// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Verdict for one hub job: read the last line of its task-log ("YYYY-MM-DD HH:MM:SS  exit:N  Nms  $ cmd", local time); red when the file is missing, the line is unreadable, the exit is not 0, or the run is older than stal_mins
// Flo: file tail bytes > last non-empty line > date + exit > local to UTC > age > Verd
// I/O: log bytes (caller) + now (ms UTC) + utcz_mins + stal_mins > Verd
// ===================================================================
const std = @import("std"); const ca = @import("ru-chek-appz.zig");
pub const Line = struct { mill: i64, code: i64 };
pub fn lastLine(byte: []const u8) []const u8 { const trim = std.mem.trimEnd(u8, byte, " \t\r\n"); const from = if (std.mem.lastIndexOfScalar(u8, trim, '\n')) |at| at + 1 else 0; return std.mem.trim(u8, trim[from..], " \t\r"); }
// days since 1970-01-01 for a civil date (proleptic Gregorian)
pub fn daysOf(year: i64, mont: i64, dayz: i64) i64 { const yadj = if (mont <= 2) year - 1 else year; const era = @divFloor(yadj, 400); const yoe = yadj - era * 400; const mp = @mod(mont + 9, 12); const doy = @divFloor(153 * mp + 2, 5) + dayz - 1; const doe = yoe * 365 + @divFloor(yoe, 4) - @divFloor(yoe, 100) + doy; return era * 146097 + doe - 719468; }
fn numz(text: []const u8) ?i64 { return std.fmt.parseInt(i64, text, 10) catch null; }
// the line's time as UTC ms (local time minus utcz_mins) and its exit code
pub fn lineRead(line: []const u8, utcz_mins: i32) ?Line { if (line.len < 19 or line[4] != '-' or line[7] != '-' or line[10] != ' ' or line[13] != ':' or line[16] != ':') return null; const year = numz(line[0..4]) orelse return null; const mont = numz(line[5..7]) orelse return null; const dayz = numz(line[8..10]) orelse return null; const hour = numz(line[11..13]) orelse return null; const mins = numz(line[14..16]) orelse return null; const secs = numz(line[17..19]) orelse return null; if (mont < 1 or mont > 12 or dayz < 1 or dayz > 31 or hour > 23 or mins > 59 or secs > 59) return null;
const at = std.mem.indexOf(u8, line, "exit:") orelse return null; var endz = at + 5; if (endz < line.len and line[endz] == '-') endz += 1; while (endz < line.len and std.ascii.isDigit(line[endz])) endz += 1; const code = numz(line[at + 5 .. endz]) orelse return null; const locl = daysOf(year, mont, dayz) * 86_400 + hour * 3600 + mins * 60 + secs; return .{ .mill = (locl - @as(i64, utcz_mins) * 60) * 1000, .code = code }; }
pub fn jobJudge(allo: std.mem.Allocator, byte: ?[]const u8, nowz: i64, utcz_mins: i32, stal_mins: u32) !ca.Verd { const data = byte orelse return .{ .stat = "redz", .note = "no task-log yet (job never ran, or a wrong id)" }; const line = lastLine(data); const one = lineRead(line, utcz_mins) orelse return .{ .stat = "redz", .note = "last log line unreadable" };
if (one.code != 0) return .{ .stat = "redz", .note = ca.clip(try std.fmt.allocPrint(allo, "last run exit {d}", .{one.code})) }; const ager = @divFloor(nowz - one.mill, 60_000); if (ager > stal_mins) return .{ .stat = "redz", .note = try std.fmt.allocPrint(allo, "stale: last run {d} min ago (limit {d})", .{ ager, stal_mins }) }; return .{ .stat = "gren" }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
