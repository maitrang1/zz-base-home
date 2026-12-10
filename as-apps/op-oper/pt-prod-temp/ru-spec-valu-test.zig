// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for one sheet value: placeholders = empty, enum code or old word, int and decimal ranges, box size, text length and control bytes
// Flo: template row + raw text > check > code, "" or null (bad)
// I/O: none (pure)
// Run: zig build test -Dfile=ru-spec-valu-test.zig
// ===================================================================
const std = @import("std"); const vz = @import("ru-spec-valu.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing;
const gear: cfgz.Tmpl = .{ .name = "gear_type", .kind = "enum", .allo = &.{ "auto", "manu" }, .oldv = &.{ "Automatic transmission", "Manual transmission" } };
const seat: cfgz.Tmpl = .{ .name = "seat_coun", .kind = "intz", .minz = 1, .maxz = 60 };
const batt: cfgz.Tmpl = .{ .name = "batt_kwhz", .kind = "decm", .minz = 1, .maxz = 300 };
const boxz: cfgz.Tmpl = .{ .name = "truc_boxz", .kind = "boxm" };
const trim: cfgz.Tmpl = .{ .name = "trim_name", .kind = "text", .lenz = 5 };
fn chk(aa: std.mem.Allocator, row: cfgz.Tmpl, raw: []const u8) !?[]const u8 { return vz.check(aa, row, raw); }
test "placeholders and blanks = empty" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); for ([_][]const u8{ "", "  ", "null", "N/A", "Unknown", "-" }) |raw| try tt.expectEqualStrings("", (try chk(aa, seat, raw)).?); }
test "enum: code or old word, any case; other = bad" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("auto", (try chk(aa, gear, "AUTO")).?); try tt.expectEqualStrings("manu", (try chk(aa, gear, "manual transmission")).?); try tt.expect((try chk(aa, gear, "cvt")) == null); }
test "numbers: range, separators, comma decimal" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("7", (try chk(aa, seat, " 7 ")).?); try tt.expect((try chk(aa, seat, "0")) == null); try tt.expect((try chk(aa, seat, "61")) == null); try tt.expect((try chk(aa, seat, "7 seats")) == null);
try tt.expectEqualStrings("87.7", (try chk(aa, batt, "87,7")).?); try tt.expect((try chk(aa, batt, "0.5")) == null); try tt.expect((try chk(aa, batt, "nan")) == null); }
test "box LxWxH and text" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("4300x1800x1700", (try chk(aa, boxz, "4300 X 1800 x 1700")).?); try tt.expect((try chk(aa, boxz, "4300x1800")) == null); try tt.expect((try chk(aa, boxz, "4300x0x1700")) == null);
try tt.expectEqualStrings("Prem", (try chk(aa, trim, " Prem ")).?); try tt.expectEqualStrings("Đặcbi", (try chk(aa, trim, "Đặcbi")).?); try tt.expect((try chk(aa, trim, "Premium")) == null); try tt.expect((try chk(aa, trim, "a\x01b")) == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
