// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Write pending match-confirmed events to one ndj file in the outbox, then mark them sent
// Flo: read pending (capped) > name = UTC stamp + first seq > live: refuse an existing name, write by temp + rename, then mark sent > dry: report only
// I/O: Dbzz + Conf + data dir + live flag + now ms (caller) > Oout; file in <data dir>/<outb_dirz>/
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const esto = @import("st-trac-evnt.zig"); const atom = @import("ut-file-atom.zig");
pub const Oout = struct { events: u64, file: []const u8, first_seq: i64, last_seq: i64, remaining: i64 };
pub fn stampOf(buff: []u8, mill: i64) ![]const u8 { const secs: u64 = @intCast(@max(@divFloor(mill, 1000), 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = secs }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); const dsec = epsz.getDaySeconds(); return std.fmt.bufPrint(buff, "{d:0>4}{d:0>2}{d:0>2}T{d:0>2}{d:0>2}{d:0>2}Z", .{ yday.year, mday.month.numeric(), mday.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour(), dsec.getSecondsIntoMinute() }); }
pub fn outbRun(allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, dbzz: *sqli.Dbzz, dirz: []const u8, live: bool, nowz: i64) !Oout { const rows = try esto.pending(dbzz, allo, conf.outb_evnt_maxz); const left = (try esto.counts(dbzz)).pend; if (rows.len == 0) return .{ .events = 0, .file = "", .first_seq = 0, .last_seq = 0, .remaining = 0 };
var sbuf: [32]u8 = undefined; const stmp = try stampOf(&sbuf, nowz); const nmzz = try std.fmt.allocPrint(allo, "trac-{s}-{d:0>8}.ndj", .{ stmp, @as(u64, @intCast(rows[0].seqz)) }); const outd = try std.fs.path.join(allo, &.{ dirz, conf.outb_dirz }); const path = try std.fs.path.join(allo, &.{ outd, nmzz }); const lastq = rows[rows.len - 1].seqz; const remn = left - @as(i64, @intCast(rows.len));
if (!live) return .{ .events = rows.len, .file = path, .first_seq = rows[0].seqz, .last_seq = lastq, .remaining = remn };
var textz: std.ArrayList(u8) = .empty; for (rows) |row| { try textz.appendSlice(allo, row.body); try textz.append(allo, '\n'); } try std.Io.Dir.cwd().createDirPath(iozz, outd); if (std.Io.Dir.cwd().statFile(iozz, path, .{})) |_| return error.OutbClash else |_| {} try atom.atomWrit(allo, iozz, path, textz.items); _ = try esto.markSent(dbzz, lastq);
return .{ .events = rows.len, .file = path, .first_seq = rows[0].seqz, .last_seq = lastq, .remaining = remn }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
