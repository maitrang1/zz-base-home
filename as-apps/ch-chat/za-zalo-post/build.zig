// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build script: exe, dist targets, auto-found tests
// Flo: CF consts > exe module > run step > dist-dev 3 targets > scan root for *-test.zig > one test run each
// I/O: sibling *.zig (project root) + -Doptimize (CLI) > zig-out/bin/za-zalo-post(.exe), zig-out/dist/<os>-<arch>/, test run
// Run: zig build | zig build test | zig build dist-dev
// ===================================================================
const std = @import("std"); const Targ = std.Build.ResolvedTarget; const Opti = std.builtin.Optimize;
const CF = .{ .exez = "za-zalo-post", .root = "ru-main-root.zig", .tail = "-test.zig", .sqld = "../../../vd-vend-deps/sqlite-3540100/sqlite-amalgamation-3540100", .sqlf = @as([]const []const u8, &.{ "-DSQLITE_THREADSAFE=1", "-DSQLITE_OMIT_LOAD_EXTENSION", "-DSQLITE_DQS=0" }), .sqpf = [_][]const u8{ "st-", "ru-", "ct-" }, .dist = [_]struct { dirz: []const u8, quer: std.Target.Query }{ .{ .dirz = "dist/windows-x86_64", .quer = .{ .cpu_arch = .x86_64, .os_tag = .windows } }, .{ .dirz = "dist/linux-x86_64", .quer = .{ .cpu_arch = .x86_64, .os_tag = .linux, .abi = .musl } }, .{ .dirz = "dist/macos-aarch64", .quer = .{ .cpu_arch = .aarch64, .os_tag = .macos } } } };
fn modzMake(buil: *std.Build, targ: Targ, opti: Opti, path: []const u8) *std.Build.Module { const modu = buil.createModule(.{ .root_source_file = buil.path(path), .target = targ, .optimize = opti, .link_libc = true }); if (needSqlz(path)) { modu.addCSourceFile(.{ .file = buil.path(CF.sqld ++ "/sqlite3.c"), .flags = CF.sqlf }); } return modu; }
fn needSqlz(path: []const u8) bool { if (std.mem.eql(u8, path, CF.root)) return true; for (CF.sqpf) |pref| if (std.mem.startsWith(u8, path, pref)) return true; return false; }
pub fn build(buil: *std.Build) void {
const targ = buil.standardTargetOptions(.{});
const opti = buil.standardOptimizeOption(.{});
const exez = buil.addExecutable(.{ .name = CF.exez, .root_module = modzMake(buil, targ, opti, CF.root) }); buil.installArtifact(exez);
const runz = buil.addRunArtifact(exez); runz.step.dependOn(buil.getInstallStep()); runz.addPassthruArgs();
buil.step("run", "Build and run za-zalo-post").dependOn(&runz.step);
const stepDevz = buil.step("dist-dev", "Build windows-x86_64 + linux-x86_64 + macos-aarch64 into zig-out/dist/");
for (CF.dist) |dist| { const exed = buil.addExecutable(.{ .name = CF.exez, .root_module = modzMake(buil, buil.resolveTargetQuery(dist.quer), .safe, CF.root) }); stepDevz.dependOn(&buil.addInstallArtifact(exed, .{ .dest_dir = .{ .override = .{ .custom = dist.dirz } }, .pdb_dir = .disabled }).step); }
const stepTest = buil.step("test", "Run every *-test.zig"); const only = buil.option([]const u8, "file", "run only this test file") orelse "";
buil.dependOnDirectoryContents(buil.path(".")); const iozz = buil.graph.io; var dirz = buil.root.root_dir.handle.openDir(iozz, ".", .{ .iterate = true }) catch @panic("project root unreadable"); defer dirz.close(iozz);
// the fake adb lives outside bin, so the installer never ships it
const fake = buil.addInstallArtifact(buil.addExecutable(.{ .name = "te-fake-andr", .root_module = modzMake(buil, targ, .debug, "te-fake-andr.zig") }), .{ .dest_dir = .{ .override = .{ .custom = "test" } }, .pdb_dir = .disabled });
var iter = dirz.iterate(); while (iter.next(iozz) catch @panic("scan project root")) |item| { if (item.kind != .file or !std.mem.endsWith(u8, item.name, CF.tail)) continue; if (only.len > 0 and !std.mem.eql(u8, item.name, only)) continue; const rela = buil.allocator.dupe(u8, item.name) catch @panic("OOM"); const runt = buil.addRunArtifact(buil.addTest(.{ .root_module = modzMake(buil, targ, .debug, rela) })); if (std.mem.startsWith(u8, item.name, "te-exez-")) { runt.step.dependOn(buil.getInstallStep()); runt.step.dependOn(&fake.step); runt.has_side_effects = true; } stepTest.dependOn(&runt.step); }
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
