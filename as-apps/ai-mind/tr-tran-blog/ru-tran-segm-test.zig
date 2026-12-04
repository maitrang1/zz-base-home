// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the segment translator
// Flo: protected spans are found > plain pieces only are sent > edges and letterless pieces stay
// I/O: fake translator
// ===================================================================
const std = @import("std"); const segm = @import("ru-tran-segm.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
const Fk = struct { calls: usize = 0, fn call(ptr: *anyopaque, allo: std.mem.Allocator, text: []const u8) anyerror![]const u8 { const sf: *Fk = @ptrCast(@alignCast(ptr)); sf.calls += 1; return std.fmt.allocPrint(allo, "{{{s}}}", .{text}); } };
test "protLen: image, link, code, double code, tag; plain gives 0" { try eq(@as(usize, 11), segm.protLen("![a](b.png) x", 0)); try eq(@as(usize, 6), segm.protLen("[a](b) x", 0)); try eq(@as(usize, 5), segm.protLen("`abc` d", 0)); try eq(@as(usize, 6), segm.protLen("``ab`` c", 0)); try eq(@as(usize, 4), segm.protLen("<br> x", 0)); try eq(@as(usize, 0), segm.protLen("[a] (b)", 0)); try eq(@as(usize, 0), segm.protLen("`open", 0)); try eq(@as(usize, 0), segm.protLen("<>", 0)); try eq(@as(usize, 0), segm.protLen("plain", 0)); }
test "code and links pass through; plain text is sent trimmed and the edges come back" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); var fk: Fk = .{}; const xl: segm.Xlat = .{ .ptr = &fk, .call = Fk.call }; try eqs("{Open the} `a.js` {file now} [link](u) {done}", try segm.translateSeg(aa, "Open the `a.js` file now [link](u) done", xl)); try eq(@as(usize, 3), fk.calls); }
test "pieces with no letters are never sent" { var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const aa = arez.allocator(); var fk: Fk = .{}; const xl: segm.Xlat = .{ .ptr = &fk, .call = Fk.call }; try eqs("`a` — `b`", try segm.translateSeg(aa, "`a` — `b`", xl)); try eq(@as(usize, 0), fk.calls); try eqs("{x}", try segm.translateSeg(aa, "x", xl)); try eqs("", try segm.translateSeg(aa, "", xl)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
