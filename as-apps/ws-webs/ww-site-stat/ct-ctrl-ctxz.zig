// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared command context: flags, settings, account root, site
// Flo: parse flags > find config (--config > WEBSITE_CONFIG > aa-conf-main.json beside the exe, up 3 folders > cwd) > strict load > account root (--account-root > WEBSITE_ACCOUNT_ROOT > config) > Ctx
// I/O: std.process.Init, the words after the subcommand, whether an account root is required > ?Ctx (null = the error is printed, exit code set)
// ===================================================================
const std = @import("std");
const ap = @import("ct-ctrl-args.zig");
const out = @import("io-outp-text.zig");
const cl = @import("cf-conf-load.zig");
const jl = @import("pa-json-load.zig");
const fa = @import("fs-file-atom.zig");
const fl = @import("ct-flag-list.zig");
const rl = @import("ru-runz-lock.zig");
const clk = @import("ti-cloc-util.zig");
const CF = .{ .cfg_name = "aa-conf-main.json", .limits_name = "so-host-limi.json", .env_cfg = "WEBSITE_CONFIG", .env_root = "WEBSITE_ACCOUNT_ROOT", .up = @as(usize, 3), .max = @as(usize, 1 << 20) };
pub const Need = enum { none, root };
pub const Ctx = struct {
io: std.Io,
a: std.mem.Allocator,
env: *const std.process.Environ.Map,
args: ap.Parsed,
cfg: cl.Config,
cfg_path: []const u8,
root: []const u8,
now_ms: i64,
live: bool,
prod: bool,
dry: bool,
json: bool,
yes: bool,
no_input: bool,
pub fn lock(c: Ctx, code: *u8) bool {
if (rl.take(c.io, c.a, c.root, c.cfg.run_budget_s, c.now_ms)) return true;
code.* = out.fail(c.io, 1, "busy", "another run is writing in {s}\nfix: wait for it to finish, then rerun", .{c.root});
return false;
}
pub fn done(c: Ctx) void {
rl.release(c.io);
}
pub fn overBudget(c: Ctx) bool {
return clk.nowMs(c.io) - c.now_ms > @as(i64, c.cfg.run_budget_s) * 1000;
}
pub fn nowS(c: Ctx) i64 {
return @divFloor(c.now_ms, 1000);
}
pub fn envGet(c: Ctx, name: []const u8) ?[]const u8 {
return c.env.get(name);
}
};
// the installed copy (~/.zz-base-bins) has no config beside it: it looks in the repo app folder instead
fn homeDirz(allo: std.mem.Allocator, dirz: []const u8) []const u8 { if (!std.mem.eql(u8, std.fs.path.basename(dirz), ".zz-base-bins")) return dirz; const home = std.fs.path.dirname(dirz) orelse return dirz; const repo = if (@import("builtin").os.tag == .windows) "E:/zz-base-home" else std.fs.path.join(allo, &.{ home, "zz-base-home" }) catch return dirz; return std.fs.path.join(allo, &.{ repo, "as-apps/ws-webs/ww-site-stat" }) catch dirz; }
fn findBesideExe(io: std.Io, a: std.mem.Allocator, name: []const u8) ?[]const u8 {
if (std.process.executableDirPathAlloc(io, a)) |exe_dir| {
var dir: []const u8 = homeDirz(a, exe_dir);
var i: usize = 0;
while (i <= CF.up) : (i += 1) {
const p = std.fs.path.join(a, &.{ dir, name }) catch return null;
if (fa.exists(io, p)) return p;
dir = std.fs.path.dirname(dir) orelse break;
}
} else |_| {}
if (fa.exists(io, name)) return name;
return null;
}
fn findConfig(io: std.Io, a: std.mem.Allocator) ?[]const u8 {
return findBesideExe(io, a, CF.cfg_name);
}
fn findLimits(io: std.Io, a: std.mem.Allocator, cfg_path: []const u8) ?[]const u8 {
const dir = std.fs.path.dirname(cfg_path) orelse ".";
const p = std.fs.path.join(a, &.{ dir, CF.limits_name }) catch return null;
if (fa.exists(io, p)) return p;
return findBesideExe(io, a, CF.limits_name);
}
fn absolute(io: std.Io, a: std.mem.Allocator, p: []const u8) ![]const u8 {
if (std.fs.path.isAbsolute(p)) return p;
const here = try std.process.currentPathAlloc(io, a);
return std.fs.path.join(a, &.{ here, p });
}
pub fn open(init: std.process.Init, rest: []const []const u8, need: Need, code: *u8) ?Ctx {
const io = init.io;
const a = init.arena.allocator();
var words: std.ArrayListUnmanaged([]const u8) = .empty;
for (rest) |w| {
if (std.mem.eql(u8, w, "-q")) continue;
words.append(a, w) catch return null;
}
var bad: []const u8 = "";
const args = ap.parse(a, words.items, &fl.VALUES, &bad) catch {
code.* = out.fail(io, 2, "usage", "flag --{s} needs a value", .{bad});
return null;
};
const env: *const std.process.Environ.Map = init.environ_map;
const none: []const u8 = "";
const cfg_path: []const u8 = args.get("config") orelse env.get(CF.env_cfg) orelse findConfig(io, a) orelse none;
if (cfg_path.len == 0) {
code.* = out.fail(io, 2, "config", "no aa-conf-main.json found beside the exe\nfix: pass --config <file>", .{});
return null;
}
const text = fa.read(io, a, cfg_path, CF.max) catch |e| {
code.* = out.fail(io, 2, "config", "cannot read config {s}: {s}", .{ cfg_path, @errorName(e) });
return null;
};
var d = jl.Diag{};
var cfg = cl.parse(a, text, &d) catch {
var b: [512]u8 = undefined;
code.* = out.fail(io, 2, "config", "config problem in {s}: {s}", .{ cfg_path, d.text(&b) });
return null;
};
const lim_path = findLimits(io, a, cfg_path) orelse {
code.* = out.fail(io, 2, "config", "no so-host-limi.json beside {s} or the exe\nfix: copy the module's so-host-limi.json there", .{cfg_path});
return null;
};
const lim_text = fa.read(io, a, lim_path, CF.max) catch |e| {
code.* = out.fail(io, 2, "config", "cannot read {s}: {s}", .{ lim_path, @errorName(e) });
return null;
};
cfg.limits = cl.parseLimits(a, lim_text, &d) catch {
var b: [512]u8 = undefined;
code.* = out.fail(io, 2, "config", "limits problem in {s}: {s}", .{ lim_path, d.text(&b) });
return null;
};
const root_raw: []const u8 = args.get("account-root") orelse env.get(CF.env_root) orelse cfg.account_root;
var root: []const u8 = "";
if (root_raw.len > 0) root = absolute(io, a, root_raw) catch root_raw;
if (need == .root and root.len == 0) {
code.* = out.fail(io, 2, "usage", "no account root\nfix: pass --account-root <partner folder>, or set account_root in {s}", .{cfg_path});
return null;
}
if (args.get("jobs")) |j| {
const n = std.fmt.parseInt(u8, j, 10) catch 0;
if (n < 1 or n > 16) {
code.* = out.fail(io, 2, "usage", "--jobs must be 1-16, got '{s}'", .{j});
return null;
}
}
const live = args.has("live");
const prod = args.has("prod");
if (prod and !live) {
code.* = out.fail(io, 2, "usage", "--prod needs --live", .{});
return null;
}
const no_input = args.has("no-input") or !(std.Io.File.stdin().isTty(io) catch false);
return .{ .io = io, .a = a, .env = env, .args = args, .cfg = cfg, .cfg_path = cfg_path, .root = root, .now_ms = clk.nowMs(io), .live = live, .prod = prod, .dry = args.has("dry-run"), .json = args.has("json"), .yes = args.has("yes"), .no_input = no_input };
}
pub fn jobs(c: Ctx) u8 {
if (c.args.get("jobs")) |j| return std.fmt.parseInt(u8, j, 10) catch c.cfg.jobs;
return c.cfg.jobs;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
