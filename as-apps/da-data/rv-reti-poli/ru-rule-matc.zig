// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pure rule helpers: name fits a pattern, files that never move (live SQLite, locks), where a file lands in the trash, clash names, the time stamp
// Flo: name + patt > fit? · name > keep? · trash + data root name + fold + relative path > target · target + stamp + n > clash name
// I/O: text in > text / bool out (arena owned); pure, no I/O
// ===================================================================
const std = @import("std");
// a live SQLite file or a lock copied or moved by a file tool is a torn copy (wo-work-mode F6): never moved
const KEEP = [_][]const u8{ ".db", ".db-wal", ".db-shm", ".db-journal", ".sqlite", ".sqlite3", ".lock" };
// one '*' at most: "*" all · "*.jpg" suffix · "log-*" prefix · "a*z" both · no '*' = exact; ASCII case ignored
pub fn nameFits(patt: []const u8, name: []const u8) bool { const star = std.mem.indexOfScalar(u8, patt, '*') orelse return std.ascii.eqlIgnoreCase(patt, name); const head = patt[0..star]; const tail = patt[star + 1 ..]; if (name.len < head.len + tail.len) return false; return std.ascii.startsWithIgnoreCase(name, head) and std.ascii.endsWithIgnoreCase(name, tail); }
pub fn keepHard(name: []const u8) bool { for (KEEP) |one| { if (std.ascii.endsWithIgnoreCase(name, one)) return true; } return false; }
// <trash>/<data root folder name>/<fold>/<relative path>: the path is kept
pub fn trshPath(allo: std.mem.Allocator, trsh: []const u8, tena: []const u8, fold: []const u8, rela: []const u8) ![]const u8 { var outp: std.ArrayList([]const u8) = .empty; try outp.append(allo, trsh); try outp.append(allo, std.fs.path.basename(tena)); var part = std.mem.splitScalar(u8, fold, '/'); while (part.next()) |one| try outp.append(allo, one); try outp.append(allo, rela); return std.fs.path.join(allo, outp.items); }
// clash: a_<stamp>.jpg, then a_<stamp>-2.jpg, -3 ... (sy-sync-rule §4)
pub fn clashName(allo: std.mem.Allocator, path: []const u8, stamp: []const u8, numz: u32) ![]const u8 { const base = std.fs.path.basename(path); const dirz = path[0 .. path.len - base.len]; const dotz = std.mem.lastIndexOfScalar(u8, base, '.'); const stem = if (dotz) |at| (if (at > 0) base[0..at] else base) else base; const extn = if (dotz) |at| (if (at > 0) base[at..] else "") else ""; if (numz < 2) return std.fmt.allocPrint(allo, "{s}{s}_{s}{s}", .{ dirz, stem, stamp, extn }); return std.fmt.allocPrint(allo, "{s}{s}_{s}-{d}{s}", .{ dirz, stem, stamp, numz, extn }); }
// yyMMdd_HHmmss in local time (UTC + utcz minutes)
pub fn stampOf(buff: *[13]u8, mill: i64, utcz: i32) []const u8 { const secs: u64 = @intCast(@max(@divFloor(mill, 1000) + @as(i64, utcz) * 60, 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = secs }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); const dsec = epsz.getDaySeconds(); return std.fmt.bufPrint(buff, "{d:0>2}{d:0>2}{d:0>2}_{d:0>2}{d:0>2}{d:0>2}", .{ yday.year % 100, mday.month.numeric(), mday.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour(), dsec.getSecondsIntoMinute() }) catch unreachable; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
