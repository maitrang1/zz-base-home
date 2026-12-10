// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for io-outp-text.zig
// Flo: alias every decl of the source > run its tests
// I/O: io-outp-text.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("io-outp-text.zig");
const builtin = zsrc.builtin;
const CF = zsrc.CF;
const JsonMode = zsrc.JsonMode;
const pa = zsrc.pa;
const put = zsrc.put;
const keepLine = zsrc.keepLine;
const noteErr = zsrc.noteErr;
const Class = zsrc.Class;
const ClassRow = zsrc.ClassRow;
const CLASSES = zsrc.CLASSES;
const classOf = zsrc.classOf;
const finish = zsrc.finish;
const jsonDoc = zsrc.jsonDoc;
const say = zsrc.say;
const err = zsrc.err;
const note = zsrc.note;
const fail = zsrc.fail;
const json = zsrc.json;
const rawOut = zsrc.rawOut;
const utf8Cut = zsrc.utf8Cut;
test "utf8Cut keeps whole letters" {
const s = "aaaaệ";
for (0..s.len + 1) |i| try std.testing.expect(std.unicode.utf8ValidateSlice(utf8Cut(s, i)));
try std.testing.expectEqualStrings("aaaa", utf8Cut(s, 5));
}
test "classOf: exit codes map to 08 classes; a known class wins" {
try std.testing.expectEqualStrings("usage", classOf(2, null).code);
try std.testing.expectEqualStrings("guard", classOf(3, null).code);
try std.testing.expectEqualStrings("never", classOf(4, null).retry);
try std.testing.expectEqualStrings("later", classOf(1, "busy").retry);
try std.testing.expectEqualStrings("unknown", classOf(1, "unsure").effects);
try std.testing.expectEqualStrings("partial", classOf(5, null).effects);
}
test "noteErr: first line is msg, a fix line is the hint, warnings do not replace the error" {
noteErr("cannot read sites/a.com\nfix: run ww-site-stat new a.com\n");
try std.testing.expectEqualStrings("cannot read sites/a.com", zsrc.err_msg);
try std.testing.expectEqualStrings("run ww-site-stat new a.com", zsrc.err_hint);
noteErr("warn: 3 missing strings\n");
try std.testing.expectEqualStrings("cannot read sites/a.com", zsrc.err_msg);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
