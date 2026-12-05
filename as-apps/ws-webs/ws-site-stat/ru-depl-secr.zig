// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Find a site's deploy secrets: env var, else its .env file in the secrets folder
// Flo: env var NAME (non-empty) > --secrets (file, or folder + <site>.env) else <secrets_dir>/<site>.env (~ = home) > NAME=value line
// I/O: Ctx, site id, var name > ?value (never printed) · the missing-token hint naming the exact file
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const fa = @import("fs-file-atom.zig");
pub const CF = .{ .flag = "secrets", .ext = ".env", .file_max = @as(usize, 64 << 10), .miss_fmt = "no Cloudflare token: set env var {s} or put {s}=<token> in {s}", .miss_text = "no Cloudflare token" };
pub fn fromFile(a: std.mem.Allocator, text: []const u8, name: []const u8) ?[]const u8 {
var it = std.mem.splitScalar(u8, text, '\n');
while (it.next()) |raw| {
const l = std.mem.trim(u8, raw, " \t\r");
if (l.len == 0 or l[0] == '#') continue;
const eq = std.mem.indexOfScalar(u8, l, '=') orelse continue;
if (!std.mem.eql(u8, std.mem.trim(u8, l[0..eq], " "), name)) continue;
const v = std.mem.trim(u8, l[eq + 1 ..], " \"'");
return a.dupe(u8, v) catch null;
}
return null;
}
pub fn secrDir(a: std.mem.Allocator, raw: []const u8, home: ?[]const u8) ?[]const u8 {
if (!std.mem.eql(u8, raw, "~") and !std.mem.startsWith(u8, raw, "~/") and !std.mem.startsWith(u8, raw, "~\\")) return raw;
const h = home orelse return null;
if (h.len == 0) return null;
return if (raw.len == 1) h else std.fs.path.join(a, &.{ h, raw[2..] }) catch null;
}
// --secrets may name the file itself; any folder (flag or config) gets <id>.env; null = ~ with no home
pub fn secrFile(io: std.Io, a: std.mem.Allocator, flag: ?[]const u8, cfg_dir: []const u8, home: ?[]const u8, id: []const u8) ?[]const u8 {
if (flag) |f| if (!fa.isDir(io, f)) return f;
const dir = flag orelse secrDir(a, cfg_dir, home) orelse return null;
const name = std.mem.concat(a, u8, &.{ id, CF.ext }) catch return null;
return std.fs.path.join(a, &.{ dir, name }) catch null;
}
pub fn secrHome(c: ctxm.Ctx) ?[]const u8 {
return if (@import("builtin").os.tag == .windows) c.envGet("USERPROFILE") orelse c.envGet("HOME") else c.envGet("HOME");
}
pub fn fileOf(c: ctxm.Ctx, id: []const u8) ?[]const u8 {
return secrFile(c.io, c.a, c.args.get(CF.flag), c.cfg.secrets_dir, secrHome(c), id);
}
pub fn secret(c: ctxm.Ctx, id: []const u8, name: []const u8) ?[]const u8 {
if (c.envGet(name)) |v| if (v.len > 0) return v;
const file = fileOf(c, id) orelse return null;
const text = (fa.readOpt(c.io, c.a, file, CF.file_max) catch return null) orelse return null;
return fromFile(c.a, text, name);
}
pub fn missMsg(c: ctxm.Ctx, id: []const u8, name: []const u8) []const u8 {
return std.fmt.allocPrint(c.a, CF.miss_fmt, .{ name, name, fileOf(c, id) orelse c.cfg.secrets_dir }) catch CF.miss_text;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
