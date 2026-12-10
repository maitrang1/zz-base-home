// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the variant key: normalize, aliases, no trim = base, year range, a typed key
// Flo: raw brand/model/trim/year > make / parse > Keyz or null
// I/O: none (pure)
// Run: zig build test -Dfile=ru-spec-keyz-test.zig
// ===================================================================
const std = @import("std"); const kz = @import("ru-spec-keyz.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing;
const alia = [_][]const []const u8{&.{ "mercedesbenz", "mercedes" }};
const nich: cfgz.Nich = .{ .bran_alia = &alia };
test "norm: lowercase, separators dropped, UTF-8 kept" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("cx5", try kz.norm(aa, " CX-5 ")); try tt.expectEqualStrings("20at", try kz.norm(aa, "2.0 A/T")); try tt.expectEqualStrings("vinfastvf8", try kz.norm(aa, "VinFast_VF 8")); try tt.expectEqualStrings("xé", try kz.norm(aa, "Xé")); }
test "make: alias, empty trim = base, bad year or empty brand = null" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const one = (try kz.make(aa, nich, "Mercedes-Benz", "C 300", "", 2021)).?; try tt.expectEqualStrings("mercedes|c300|base|2021", one.iden); try tt.expectEqualStrings("base", one.trim);
const two = (try kz.make(aa, nich, "Mazda", "CX-5", "2.0 Luxury", 2023)).?; try tt.expectEqualStrings("mazda|cx5|20luxury|2023", two.iden); try tt.expect((try kz.make(aa, nich, "Mazda", "CX-5", "", 1949)) == null); try tt.expect((try kz.make(aa, nich, "Mazda", "CX-5", "", 2101)) == null); try tt.expect((try kz.make(aa, nich, " - ", "CX-5", "", 2023)) == null); try tt.expect((try kz.make(aa, nich, "Mazda", "", "", 2023)) == null); }
test "parse: 4 parts, base, normalized again; wrong shape = null" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("mazda|cx5|base|2023", (try kz.parse(aa, nich, "Mazda|CX-5|base|2023")).?.iden); try tt.expectEqualStrings("mercedes|c300|amg|2021", (try kz.parse(aa, nich, "mercedesbenz|c300|AMG| 2021")).?.iden);
try tt.expect((try kz.parse(aa, nich, "mazda|cx5|2023")) == null); try tt.expect((try kz.parse(aa, nich, "mazda|cx5|base|2023|x")) == null); try tt.expect((try kz.parse(aa, nich, "mazda|cx5|base|year")) == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
