// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for cf-conf-load: defaults, unknown keys, ranges
// Flo: JSON samples > parse > assert Conf or BadConfig
// I/O: JSON text (tests) > pass or fail
// Run: zig build test -Dfile=cf-conf-load-test.zig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
fn arenaz() std.heap.ArenaAllocator { return std.heap.ArenaAllocator.init(std.testing.allocator); }
test "empty object gives the defaults" { var ar = arenaz(); defer ar.deinit(); const conf = try cfgz.confPars(ar.allocator(), "{}"); try std.testing.expectEqual(@as(u32, 5000), conf.busy_msec); try std.testing.expectEqualStrings("FULL", conf.sqli_sync_dire); try std.testing.expect(conf.prov_enab); try std.testing.expectEqual(@as(u32, 1000), conf.impo_batc_rows); }
test "the shipped aa-conf-main.json equals the code defaults" { var ar = arenaz(); defer ar.deinit(); const text = try std.Io.Dir.cwd().readFileAlloc(std.testing.io, "aa-conf-main.json", ar.allocator(), .limited(65536)); const conf = try cfgz.confPars(ar.allocator(), text); const dflt: cfgz.Conf = .{}; inline for (@typeInfo(cfgz.Conf).@"struct".field_names) |fnam| { const one = @field(conf, fnam); const two = @field(dflt, fnam); if (@TypeOf(one) == []const u8) { try std.testing.expectEqualStrings(two, one); } else try std.testing.expectEqual(two, one); } }
test "unknown key is refused by name" { var ar = arenaz(); defer ar.deinit(); try std.testing.expectError(error.BadConfig, cfgz.confPars(ar.allocator(), "{\"bogus_keyz\":1}")); try std.testing.expectEqualStrings("bogus_keyz", cfgz.confKeyz(ar.allocator(), "{\"busy_msec\":1,\"bogus_keyz\":1}").?); try std.testing.expect(cfgz.confKeyz(ar.allocator(), "{\"busy_msec\":1000}") == null); }
test "wrong type, bad JSON and out-of-range values are BadConfig" { var ar = arenaz(); defer ar.deinit(); const bads = [_][]const u8{ "{\"busy_msec\":\"x\"}", "not json", "{\"busy_msec\":10}", "{\"sqli_sync_dire\":\"OFF\"}", "{\"sqli_sync_file\":\"fast\"}", "{\"impo_batc_rows\":0}", "{\"impo_batc_rows\":100001}", "{\"impo_rows_maxz\":0}", "{\"meta_byte_maxz\":1}", "{\"name_byte_maxz\":0}", "{\"keyz_retr_maxz\":0}", "{\"list_rows_dflt\":2000,\"list_rows_maxz\":1000}", "{\"data_dirz_wind\":\"\"}" }; for (bads) |item| try std.testing.expectError(error.BadConfig, cfgz.confPars(ar.allocator(), item)); }
test "missing file gives defaults; data dir picks the OS path" { var ar = arenaz(); defer ar.deinit(); const conf = try cfgz.confLoad(ar.allocator(), std.testing.io, ".zig-cache/no-such-conf.json"); try std.testing.expectEqual(@as(u32, 5000), conf.busy_msec); const dirz = cfgz.dataDirz(conf); try std.testing.expect(dirz.len > 0); if (@import("builtin").os.tag == .windows) { try std.testing.expect(std.mem.startsWith(u8, dirz, "E:")); } else try std.testing.expect(dirz[0] == '~'); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
