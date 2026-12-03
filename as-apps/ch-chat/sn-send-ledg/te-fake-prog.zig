// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper only, never shipped: a fake guard or adapter for the contract tests
// Flo: args = EXITCODE SECONDS LOGFILE [rest...] > sleep > append one line (the rest) to LOGFILE > exit with the code
// I/O: argv (test) > log line on disk, exit code
// ===================================================================
const std = @import("std");
pub fn main(init: std.process.Init) void { const allo = init.arena.allocator(); var iter = init.minimal.args.iterateAllocator(allo) catch std.process.exit(99); _ = iter.next(); const codz = iter.next() orelse std.process.exit(99); const secs = iter.next() orelse std.process.exit(99); const logf = iter.next() orelse std.process.exit(99); var line: std.ArrayList(u8) = .empty; while (iter.next()) |item| { line.appendSlice(allo, item) catch {}; line.append(allo, '|') catch {}; } line.append(allo, '\n') catch {}; const nsec = std.fmt.parseInt(i64, secs, 10) catch 0; if (nsec > 0) init.io.sleep(std.Io.Duration.fromSeconds(nsec), .awake) catch {}; if (!std.mem.eql(u8, logf, "-")) { var file = std.Io.Dir.cwd().createFile(init.io, logf, .{ .read = true, .truncate = false }) catch std.process.exit(98); defer file.close(init.io); const lenz = file.length(init.io) catch 0; file.writePositionalAll(init.io, line.items, lenz) catch std.process.exit(98); } std.process.exit(std.fmt.parseInt(u8, codz, 10) catch 97); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
