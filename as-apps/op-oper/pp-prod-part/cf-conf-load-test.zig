// Tests: cf-conf-load.zig
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing;
fn pars(text: []const u8) !cfgz.Conf { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); return cfgz.confPars(ar.allocator(), text); }
fn cate(comptime body: []const u8) !cfgz.Conf { return pars("{\"nich_list\":{\"cars\":{\"cate_list\":{\"x\":" ++ body ++ "}}}}"); }
test "the shipped config loads and reads its categories" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const conf = try cfgz.confLoad(ar.allocator(), tt.io, "aa-conf-main.json"); try tt.expect(cfgz.partReady(conf)); try tt.expectEqual(@as(usize, 8), cfgz.nichGet(conf, "cars").?.cate_list.map.count()); }
test "a good rule passes, a bad one is refused" { _ = try cate("{\"from\":\"spec:fuel_type\"}"); try tt.expectError(error.BadConfig, cate("{\"from\":\"color\"}")); try tt.expectError(error.BadConfig, cate("{\"from\":\"bran\",\"band_list\":[1]}")); try tt.expectError(error.BadConfig, cate("{\"from\":\"price\",\"band_list\":[5,5]}")); try tt.expectError(error.BadConfig, cate("{\"from\":\"price\",\"unit\":0}")); try tt.expectError(error.BadConfig, pars("{\"nope\":1}")); }
test "partner id and folder shape" { try tt.expect(cfgz.foldOk("a000/b000/c000")); try tt.expect(!cfgz.foldOk("a000/b000/../0")); try tt.expect(!cfgz.partOk("../x")); }
