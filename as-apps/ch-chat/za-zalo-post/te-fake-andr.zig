// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: A fake adb for tests: the serial is a folder that plays the phone
// Flo: log the command > answer it; each tap moves to the next screen file
// I/O: argv (-s <dir> ...) > stdout, <dir>/calls.log, <dir>/at
// ===================================================================
const std = @import("std");
pub fn main(init: std.process.Init) !void {
const allo = init.arena.allocator(); var argv: std.ArrayList([]const u8) = .empty; var iter = try init.minimal.args.iterateAllocator(allo); _ = iter.next(); while (iter.next()) |item| try argv.append(allo, item);
if (argv.items.len < 3 or !std.mem.eql(u8, argv.items[0], "-s")) return;
var dirz = try std.Io.Dir.cwd().openDir(init.io, argv.items[1], .{}); defer dirz.close(init.io);
const line = try std.mem.join(allo, " ", argv.items[2..]); const old = dirz.readFileAlloc(init.io, "calls.log", allo, .limited(1048576)) catch ""; try dirz.writeFile(init.io, .{ .sub_path = "calls.log", .data = try std.fmt.allocPrint(allo, "{s}{s}\n", .{ old, line }) });
const num = std.fmt.parseInt(u32, dirz.readFileAlloc(init.io, "at", allo, .limited(16)) catch "0", 10) catch 0; const has = std.mem.find; var out: []const u8 = "";
if (has(u8, line, "get-state") != null) out = "device\n" else if (has(u8, line, "ime list") != null) out = "com.android.adbkeyboard/.AdbIME\n" else if (has(u8, line, "settings get") != null) out = "com.old/.Keys\n" else if (has(u8, line, "uiautomator dump") != null) out = "UI hierchary dumped to: /sdcard/zz-ui.xml\n" else if (has(u8, line, "exec-out cat") != null) out = dirz.readFileAlloc(init.io, try std.fmt.allocPrint(allo, "screen{d}.xml", .{num}), allo, .limited(65536)) catch "" else if (has(u8, line, "input tap") != null) try dirz.writeFile(init.io, .{ .sub_path = "at", .data = try std.fmt.allocPrint(allo, "{d}", .{num + 1}) });
try std.Io.File.stdout().writeStreamingAll(init.io, out); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
