// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build script: exe, dist targets, auto-found tests
// Flo: root module + sqlite C > exe > run step > dist-dev 3 targets > one test run per *-test.zig > verify step
// I/O: sibling *.zig (project root) + -Doptimize (CLI) > zig-out/bin/ww-site-stat(.exe), zig-out/dist/<os>-<arch>/
// Run: zig build | zig build test | zig build dist-dev | zig build verify
// ===================================================================
const std = @import("std");
const zon = @import("build.zig.zon");
const SQLI_DIR = "vendor/sqlite";
const DIST = [_]struct { dirz: []const u8, quer: std.Target.Query }{ .{ .dirz = "dist/windows-x86_64", .quer = .{ .cpu_arch = .x86_64, .os_tag = .windows } }, .{ .dirz = "dist/linux-x86_64", .quer = .{ .cpu_arch = .x86_64, .os_tag = .linux, .abi = .musl } }, .{ .dirz = "dist/macos-aarch64", .quer = .{ .cpu_arch = .aarch64, .os_tag = .macos } } };
fn rootModule(b: *std.Build, target: std.Build.ResolvedTarget, opt: std.builtin.Optimize, opts: *std.Build.Step.Options, strip: ?bool, root: []const u8) *std.Build.Module {
const m = b.createModule(.{ .root_source_file = b.path(root), .target = target, .optimize = opt, .link_libc = true, .strip = strip });
m.addImport("build_options", opts.createModule());
m.addIncludePath(b.path(SQLI_DIR));
m.addCSourceFile(.{
.file = b.path(SQLI_DIR ++ "/sqlite3.c"),
.flags = if (opt == .debug) &.{ "-DSQLITE_THREADSAFE=1", "-DSQLITE_OMIT_LOAD_EXTENSION", "-DSQLITE_DEFAULT_MEMSTATUS=0", "-DSQLITE_DQS=0", "-O0" } else &.{ "-DSQLITE_THREADSAFE=1", "-DSQLITE_OMIT_LOAD_EXTENSION", "-DSQLITE_DEFAULT_MEMSTATUS=0", "-DSQLITE_DQS=0", "-O2" },
});
return m;
}
pub fn build(b: *std.Build) void {
const target = b.standardTargetOptions(.{});
const user_opt = b.option(std.builtin.Optimize, "optimize", "Debug | ReleaseSafe (default for the exe) | ReleaseFast | ReleaseSmall");
const strip = b.option(bool, "strip", "drop debug info from the exe (smaller release binaries)");
const opts = b.addOptions();
opts.addOption([]const u8, "version", zon.version);
const exe = b.addExecutable(.{ .name = "ww-site-stat", .root_module = rootModule(b, target, user_opt orelse .safe, opts, strip, "ru-main-root.zig") });
b.installArtifact(exe);
const run_cmd = b.addRunArtifact(exe);
run_cmd.step.dependOn(b.getInstallStep());
run_cmd.addPassthruArgs();
const run_step = b.step("run", "Run ww-site-stat");
run_step.dependOn(&run_cmd.step);
const step_dev = b.step("dist-dev", "Build windows-x86_64 + linux-x86_64 + macos-aarch64 into zig-out/dist/");
for (DIST) |dist| {
const exed = b.addExecutable(.{ .name = "ww-site-stat", .root_module = rootModule(b, b.resolveTargetQuery(dist.quer), .safe, opts, strip, "ru-main-root.zig") });
step_dev.dependOn(&b.addInstallArtifact(exed, .{ .dest_dir = .{ .override = .{ .custom = dist.dirz } }, .pdb_dir = .disabled }).step);
}
const only = b.option([]const u8, "file", "run only this test file") orelse "";
const test_step = b.step("test", "Run all module tests (offline)");
b.dependOnDirectoryContents(b.path("."));
var dirz = b.root.root_dir.handle.openDir(b.graph.io, ".", .{ .iterate = true }) catch @panic("project root unreadable");
defer dirz.close(b.graph.io);
var iter = dirz.iterate();
while (iter.next(b.graph.io) catch @panic("scan project root")) |item| {
if (item.kind != .file or !std.mem.endsWith(u8, item.name, "-test.zig")) continue;
if (only.len > 0 and !std.mem.eql(u8, item.name, only)) continue;
const rela = b.allocator.dupe(u8, item.name) catch @panic("OOM");
const tests = b.addTest(.{ .root_module = rootModule(b, target, .debug, opts, null, rela) });
test_step.dependOn(&b.addRunArtifact(tests).step);
}
const e2e = b.addSystemCommand(&.{ "bash", "tests/e2e.sh" });
e2e.step.dependOn(b.getInstallStep());
const verify_step = b.step("verify", "Run tests/e2e.sh against the installed exe");
verify_step.dependOn(&e2e.step);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
