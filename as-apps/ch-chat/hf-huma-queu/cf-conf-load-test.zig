// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for cf-conf-load: defaults, unknown keys, ranges, shipped file
// Flo: parse JSON text > assert Conf or the exact error
// I/O: reads the shipped aa-conf-main.json (cwd = app folder) + scratch text
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
fn bad(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectError(error.BadConfig, cfgz.confPars(ar.allocator(), text)); }
fn okay(text: []const u8) !void { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); _ = try cfgz.confPars(ar.allocator(), text); }
test "empty object gives the code defaults" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const conf = try cfgz.confPars(ar.allocator(), "{}"); try std.testing.expectEqual(@as(u32, 300), conf.ctxz_byte_maxz); try std.testing.expectEqual(@as(u32, 80), conf.rsnz_byte_maxz); try std.testing.expectEqual(@as(u32, 5000), conf.busy_msec); }
test "the shipped aa-conf-main.json has exactly the code defaults" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const conf = try cfgz.confLoad(allo, std.testing.io, "aa-conf-main.json"); const dflt: cfgz.Conf = .{}; inline for (@typeInfo(cfgz.Conf).@"struct".field_names) |nmzz| { const lhs = @field(conf, nmzz); const rhs = @field(dflt, nmzz); if (@TypeOf(lhs) == []const u8) { try std.testing.expectEqualStrings(rhs, lhs); } else try std.testing.expectEqual(rhs, lhs); } const byte = try std.Io.Dir.cwd().readFileAlloc(std.testing.io, "aa-conf-main.json", allo, .limited(65536)); const valu = try std.json.parseFromSliceLeaky(std.json.Value, allo, byte, .{}); try std.testing.expectEqual(@typeInfo(cfgz.Conf).@"struct".field_names.len, valu.object.count()); }
test "a missing file gives defaults" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const conf = try cfgz.confLoad(ar.allocator(), std.testing.io, "no-such-conf.json"); try std.testing.expectEqual(@as(u32, 5000), conf.busy_msec); }
test "unknown key, wrong type, not JSON, not an object are refused" { try bad("{\"bogus_keyz\":1}"); try bad("{\"busy_msec\":\"x\"}"); try bad("{\"busy_msec\":1.5}"); try bad("nope"); try bad("[]"); try bad("{\"ctxz_byte_maxz\":\"x\"}"); }
test "ranges: each edge in and one out" { try okay("{\"busy_msec\":100}"); try bad("{\"busy_msec\":99}"); try okay("{\"ctxz_byte_maxz\":1}"); try bad("{\"ctxz_byte_maxz\":0}"); try bad("{\"ctxz_byte_maxz\":4097}"); try okay("{\"rsnz_byte_maxz\":512}"); try bad("{\"rsnz_byte_maxz\":513}"); try okay("{\"ownr_byte_maxz\":512}"); try bad("{\"ownr_byte_maxz\":0}"); try okay("{\"idzz_byte_maxz\":512}"); try bad("{\"idzz_byte_maxz\":0}"); try bad("{\"list_rows_dflt\":0}"); try bad("{\"list_rows_dflt\":2000}"); try bad("{\"outb_rows_maxz\":0}"); }
test "sync mode and data dirs" { try okay("{\"sqli_sync_dire\":\"NORMAL\"}"); try bad("{\"sqli_sync_dire\":\"OFF\"}"); try bad("{\"data_dirz_wind\":\"\"}"); try bad("{\"data_dirz_unix\":\"\"}"); }
test "data dir follows the OS" { const conf: cfgz.Conf = .{ .data_dirz_wind = "W", .data_dirz_unix = "U" }; try std.testing.expectEqualStrings(if (@import("builtin").os.tag == .windows) "W" else "U", cfgz.dataDirz(conf)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
