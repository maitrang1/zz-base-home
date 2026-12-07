// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-link-text: amount format and template fill
// Flo: amount > dotted text + unit; template > filled text per state
// I/O: none (pure)
// Run: zig build test -Dfile=ru-link-text-test.zig
// ===================================================================
const std = @import("std"); const text = @import("ru-link-text.zig"); const es = std.testing.expectEqualStrings;
test "amount gets a dot every 3 digits and the unit" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try es("0đ", try text.amntText(aa, 0, "đ")); try es("999đ", try text.amntText(aa, 999, "đ")); try es("1.000đ", try text.amntText(aa, 1000, "đ")); try es("150.000đ", try text.amntText(aa, 150000, "đ")); try es("1.234.567 VND", try text.amntText(aa, 1234567, " VND")); try es("-12.000", try text.amntText(aa, -12000, "")); }
test "each state picks its template and fills every hole; want and others give no text" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const conf: @import("cf-conf-load.zig").Conf = .{ .text_link_tmpl = "{order}|{amount}|{url}|{url}", .text_paid_tmpl = "P {amount}", .text_canc_tmpl = "C {order}", .text_expd_tmpl = "E {order} {url}" }; try es("SO-1|150.000đ|https://u|https://u", try text.textFor(aa, conf, "link", "SO-1", 150000, "https://u")); try es("P 2.000đ", try text.textFor(aa, conf, "paid", "SO-1", 2000, "")); try es("C SO-1", try text.textFor(aa, conf, "canc", "SO-1", 1, "")); try es("E SO-1 https://u", try text.textFor(aa, conf, "expd", "SO-1", 1, "https://u")); try es("", try text.textFor(aa, conf, "want", "SO-1", 1, "")); try es("", try text.textFor(aa, conf, "misz", "SO-1", 1, "")); }
test "a value that looks like a hole is not filled twice" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try es("{amount}", try text.fill(ar.allocator(), "{order}", "{amount}", "X", "")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
