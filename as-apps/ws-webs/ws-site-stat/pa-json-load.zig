// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Strictly parse a JSON settings file into a struct
// Flo: strip BOM > scanner with diagnostics > parse (unknown fields refused, strings copied) > on error: name the last key before the error offset
// I/O: comptime type, arena, file text > T or error + Diag{ line, col, key, why }
// ===================================================================
pub const std = @import("std");
pub const Diag = struct {
line: u64 = 0,
col: u64 = 0,
key: []const u8 = "",
why: []const u8 = "",
pub fn text(d: Diag, buf: []u8) []const u8 {
if (d.key.len > 0) return std.fmt.bufPrint(buf, "{s} \"{s}\" (line {d}, column {d})", .{ d.why, d.key, d.line, d.col }) catch d.why;
return std.fmt.bufPrint(buf, "{s} (line {d}, column {d})", .{ d.why, d.line, d.col }) catch d.why;
}
};
pub fn stripBom(t: []const u8) []const u8 {
return if (std.mem.startsWith(u8, t, "\xEF\xBB\xBF")) t[3..] else t;
}
pub fn stringBefore(t: []const u8, off: usize) []const u8 {
var j: usize = @min(off, t.len);
while (j > 0 and std.mem.indexOfScalar(u8, " \t\r\n:", t[j - 1]) != null) j -= 1;
if (j == 0 or t[j - 1] != '"') return "";
const end = j - 1;
var s = end;
while (s > 0 and t[s - 1] != '"') s -= 1;
return if (s == 0) "" else t[s..end];
}
pub fn keyBefore(t: []const u8, off: usize) []const u8 {
var i: usize = @min(off, t.len);
while (i > 0) {
i -= 1;
if (t[i] != ':') continue;
var j = i;
while (j > 0 and (t[j - 1] == ' ' or t[j - 1] == '\t' or t[j - 1] == '\r' or t[j - 1] == '\n')) j -= 1;
if (j == 0 or t[j - 1] != '"') continue;
const end = j - 1;
var s = end;
while (s > 0 and t[s - 1] != '"') s -= 1;
if (s == 0) return "";
return t[s..end];
}
return "";
}
pub fn whyOf(e: anyerror) []const u8 {
return switch (e) {
error.UnknownField => "unknown key",
error.DuplicateField => "duplicate key",
error.MissingField => "missing key",
error.UnexpectedToken, error.InvalidCharacter, error.Overflow, error.InvalidNumber, error.InvalidEnumTag, error.LengthMismatch => "wrong value type for key",
error.SyntaxError, error.UnexpectedEndOfInput => "not valid JSON",
else => "cannot read",
};
}
pub fn parse(comptime T: type, a: std.mem.Allocator, text: []const u8, d: *Diag) !T {
const t = stripBom(text);
var sc = std.json.Scanner.initCompleteInput(a, t);
defer sc.deinit();
var jd = std.json.Diagnostics{};
sc.enableDiagnostics(&jd);
return std.json.parseFromTokenSourceLeaky(T, a, &sc, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch |e| {
d.line = jd.getLine();
d.col = jd.getColumn();
d.why = whyOf(e);
const off: usize = @intCast(jd.getByteOffset());
if (e == error.UnknownField or e == error.DuplicateField) d.key = stringBefore(t, off) else if (e != error.SyntaxError and e != error.UnexpectedEndOfInput) d.key = keyBefore(t, off);
if (e == error.MissingField) d.key = "";
return e;
};
}
pub const Demo = struct { name: []const u8 = "x", n: u8 = 2, sub: struct { on: bool = false } = .{} };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
