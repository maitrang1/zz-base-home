// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for config lookup from the exe folder
// Flo: tmp app folder with zig-out/bin + conf at the root > confPath from bin > found; from a bare folder > null
// I/O: none live > pass or fail
// Run: zig build test
// ===================================================================
const std = @import("std"); const ctxz = @import("ct-ctrl-ctxz.zig"); const T = std.testing;
test "the config is found two folders above the exe, whatever the working folder" { var tmpz = T.tmpDir(.{}); defer tmpz.cleanup(); var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const alo = aren.allocator(); try tmpz.dir.createDirPath(T.io, "zig-out/bin"); try tmpz.dir.createDirPath(T.io, "bare"); try tmpz.dir.writeFile(T.io, .{ .sub_path = "aa-conf-main.json", .data = "{}" }); const root = try std.fmt.allocPrint(alo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); const hit = ctxz.confPath(alo, T.io, try std.fmt.allocPrint(alo, "{s}/zig-out/bin", .{root})) orelse return error.TestUnexpectedResult; try T.expect(std.mem.endsWith(u8, hit, "aa-conf-main.json")); try T.expect(ctxz.confPath(alo, T.io, try std.fmt.allocPrint(alo, "{s}/bare", .{root})) == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
