// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build script for zm-zipp-post-matc: exe + tests
// Flo: exe module > install > test step runs ru-zipp-matc-test.zig
// I/O: zig build · zig build test; exe lands in zig-out/bin
// ===================================================================
const std = @import("std");
pub fn build(buil: *std.Build) void { const targ = buil.standardTargetOptions(.{}); const opti = buil.standardOptimizeOption(.{}); const exez = buil.addExecutable(.{ .name = "zm-zipp-post-matc", .root_module = buil.createModule(.{ .root_source_file = buil.path("ru-main-root.zig"), .target = targ, .optimize = opti }) }); buil.installArtifact(exez); const tezt = buil.addTest(.{ .root_module = buil.createModule(.{ .root_source_file = buil.path("ru-zipp-matc-test.zig"), .target = targ, .optimize = opti }) }); buil.step("test", "Run the matcher tests").dependOn(&buil.addRunArtifact(tezt).step); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
