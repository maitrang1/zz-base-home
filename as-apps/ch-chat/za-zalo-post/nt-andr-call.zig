// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Talk to one Android phone through adb
// Flo: start the adb server > one command per call to one serial > read screen, tap, type, push
// I/O: exe + serial (caller) > phone actions, screen XML
// ===================================================================
const std = @import("std"); const tool = @import("ru-post-runz.zig");
const CF = .{ .dump = "/sdcard/zz-ui.xml", .ime = "com.android.adbkeyboard/.AdbIME" };
pub const Andr = struct { allo: std.mem.Allocator, iozz: std.Io, exec: []const u8, seri: []const u8, secs: u32,
fn call(self: Andr, words: []const []const u8) !tool.Text { var argv: std.ArrayList([]const u8) = .empty; try argv.appendSlice(self.allo, &.{ self.exec, "-s", self.seri }); try argv.appendSlice(self.allo, words); return tool.textOf(self.allo, self.iozz, self.secs, argv.items); }
fn must(self: Andr, words: []const []const u8) ![]const u8 { const got = try self.call(words); if (got.code != 0) return error.AndrFail; return got.out; }
// the server must be started apart: started by a piped call it keeps the pipe open
pub fn start(self: Andr) !void { var child = std.process.spawn(self.iozz, .{ .argv = &.{ self.exec, "start-server" }, .create_no_window = true, .stdin = .ignore, .stdout = .ignore, .stderr = .ignore }) catch return error.NoAdb; const term = child.wait(self.iozz) catch return error.NoAdb; if (term != .exited or term.exited != 0) return error.NoAdb; const got = try self.call(&.{"get-state"}); if (got.code != 0 or !std.mem.startsWith(u8, got.out, "device")) return error.NoPhone; }
pub fn key(self: Andr, name: []const u8) !void { _ = try self.must(&.{ "shell", "input", "keyevent", name }); }
pub fn tap(self: Andr, x: u32, y: u32) !void { _ = try self.must(&.{ "shell", "input", "tap", try std.fmt.allocPrint(self.allo, "{d}", .{x}), try std.fmt.allocPrint(self.allo, "{d}", .{y}) }); }
pub fn stopApp(self: Andr, pkg: []const u8) !void { _ = try self.must(&.{ "shell", "am", "force-stop", pkg }); }
pub fn openApp(self: Andr, pkg: []const u8) !void { _ = try self.must(&.{ "shell", "monkey", "-p", pkg, "-c", "android.intent.category.LAUNCHER", "1" }); }
pub fn push(self: Andr, src: []const u8, dirz: []const u8, name: []const u8) !void { const dest = try std.fmt.allocPrint(self.allo, "{s}/{s}", .{ dirz, name }); _ = try self.must(&.{ "shell", "mkdir", "-p", dirz }); _ = try self.must(&.{ "push", src, dest }); _ = try self.must(&.{ "shell", "am", "broadcast", "-a", "android.intent.action.MEDIA_SCANNER_SCAN_FILE", "-d", try std.fmt.allocPrint(self.allo, "file://{s}", .{dest}) }); }
// null while the screen will not hold still (a playing video) or the dump fails
pub fn screen(self: Andr) !?[]const u8 { const made = try self.call(&.{ "shell", "uiautomator", "dump", CF.dump }); if (made.code != 0 or std.mem.find(u8, made.out, "dumped to") == null) return null; const got = try self.call(&.{ "exec-out", "cat", CF.dump }); if (got.code != 0 or std.mem.find(u8, got.out, "<hierarchy") == null) return null; return got.out; }
// the phone's own keyboard cannot take Vietnamese from a PC: ADBKeyBoard does
pub fn keyboardOn(self: Andr) ![]const u8 { const list = try self.must(&.{ "shell", "ime", "list", "-s", "-a" }); if (std.mem.find(u8, list, CF.ime) == null) return error.NoKeyb; const prev = std.mem.trim(u8, try self.must(&.{ "shell", "settings", "get", "secure", "default_input_method" }), " \r\n"); _ = try self.must(&.{ "shell", "ime", "enable", CF.ime }); _ = try self.must(&.{ "shell", "ime", "set", CF.ime }); return prev; }
pub fn keyboardOff(self: Andr, prev: []const u8) !void { for (prev) |chr| { if (!std.ascii.isAlphanumeric(chr) and std.mem.findScalar(u8, "./_-", chr) == null) return error.AndrFail; } if (prev.len > 0) _ = try self.must(&.{ "shell", "ime", "set", prev }); }
// base64: no user text ever reaches the phone shell as is
pub fn typeText(self: Andr, text: []const u8) !void { const enc = std.base64.standard.Encoder; const buff = try self.allo.alloc(u8, enc.calcSize(text.len)); _ = try self.must(&.{ "shell", "am", "broadcast", "-a", "ADB_INPUT_B64", "--es", "msg", enc.encode(buff, text) }); } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
