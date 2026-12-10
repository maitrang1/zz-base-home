// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Split command-line words into positionals, flags and switches
// Flo: walk args > --name=value or --name value (if name takes a value) or switch > else positional
// I/O: argv slice (without program name), value-flag names > Parsed{ pos, pairs, switches } with lookup helpers
// ===================================================================
pub const std = @import("std");
pub const Pair = struct { k: []const u8, v: []const u8 };
pub const Parsed = struct {
pos: []const []const u8,
pairs: []const Pair,
switches: []const []const u8,
pub fn get(self: Parsed, name: []const u8) ?[]const u8 {
var r: ?[]const u8 = null;
for (self.pairs) |p| if (std.mem.eql(u8, p.k, name)) {
r = p.v;
};
return r;
}
pub fn all(self: Parsed, a: std.mem.Allocator, name: []const u8) ![]const []const u8 {
var out: std.ArrayListUnmanaged([]const u8) = .empty;
for (self.pairs) |p| if (std.mem.eql(u8, p.k, name)) try out.append(a, p.v);
return out.toOwnedSlice(a);
}
pub fn has(self: Parsed, name: []const u8) bool {
for (self.switches) |s| if (std.mem.eql(u8, s, name)) return true;
return false;
}
pub fn at(self: Parsed, i: usize) ?[]const u8 {
return if (i < self.pos.len) self.pos[i] else null;
}
};
pub const ArgErro = error{MissingValue};
pub fn inList(list: []const []const u8, name: []const u8) bool {
for (list) |v| if (std.mem.eql(u8, v, name)) return true;
return false;
}
pub fn firstUnknown(argv: []const []const u8, switches: []const []const u8, value_flags: []const []const u8) ?[]const u8 {
var i: usize = 0;
while (i < argv.len) : (i += 1) {
const w = argv[i];
if (std.mem.eql(u8, w, "--")) return null;
if (!std.mem.startsWith(u8, w, "--")) continue;
const body = w[2..];
const eq = std.mem.indexOfScalar(u8, body, '=');
const name = if (eq) |e| body[0..e] else body;
const is_val = inList(value_flags, name);
if (!is_val and !inList(switches, name)) return w;
if (!is_val and eq != null) return w;
if (is_val and eq == null) i += 1;
}
return null;
}
pub fn hasSwitch(argv: []const []const u8, value_flags: []const []const u8, word: []const u8) bool {
var i: usize = 0;
while (i < argv.len) : (i += 1) {
const w = argv[i];
if (std.mem.eql(u8, w, "--")) return false;
if (std.mem.eql(u8, w, word)) return true;
if (!std.mem.startsWith(u8, w, "--") or std.mem.indexOfScalar(u8, w, '=') != null) continue;
if (inList(value_flags, w[2..])) i += 1;
}
return false;
}
pub fn firstDash(argv: []const []const u8, value_flags: []const []const u8) ?[]const u8 {
var i: usize = 0;
while (i < argv.len) : (i += 1) {
const w = argv[i];
if (std.mem.eql(u8, w, "--")) return null;
if (std.mem.startsWith(u8, w, "--")) {
if (std.mem.indexOfScalar(u8, w, '=') == null and inList(value_flags, w[2..])) i += 1;
continue;
}
if (w.len < 2 or w[0] != '-') continue;
if (inList(&.{ "-q", "-h", "-V" }, w)) continue;
return w;
}
return null;
}
pub fn countPos(argv: []const []const u8, value_flags: []const []const u8, first_extra: usize) ?[]const u8 {
var n: usize = 0;
var i: usize = 0;
var rest = false;
while (i < argv.len) : (i += 1) {
const w = argv[i];
if (!rest and std.mem.eql(u8, w, "--")) {
rest = true;
continue;
}
if (!rest and std.mem.startsWith(u8, w, "--")) {
if (std.mem.indexOfScalar(u8, w, '=') == null and inList(value_flags, w[2..])) i += 1;
continue;
}
if (!rest and std.mem.eql(u8, w, "-q")) continue;
n += 1;
if (n > first_extra) return w;
}
return null;
}
pub fn parse(a: std.mem.Allocator, argv: []const []const u8, value_flags: []const []const u8, bad: *[]const u8) !Parsed {
var pos: std.ArrayListUnmanaged([]const u8) = .empty;
var pairs: std.ArrayListUnmanaged(Pair) = .empty;
var sw: std.ArrayListUnmanaged([]const u8) = .empty;
var i: usize = 0;
var rest = false;
while (i < argv.len) : (i += 1) {
const w = argv[i];
if (!rest and std.mem.eql(u8, w, "--")) {
rest = true;
continue;
}
if (rest or !std.mem.startsWith(u8, w, "--")) {
try pos.append(a, w);
continue;
}
const body = w[2..];
if (std.mem.indexOfScalar(u8, body, '=')) |eq| {
try pairs.append(a, .{ .k = body[0..eq], .v = body[eq + 1 ..] });
continue;
}
if (!inList(value_flags, body)) {
try sw.append(a, body);
continue;
}
const next_is_flag = i + 1 < argv.len and std.mem.startsWith(u8, argv[i + 1], "--") and inList(value_flags, argv[i + 1][2..]);
if (i + 1 >= argv.len or next_is_flag) {
bad.* = body;
return ArgErro.MissingValue;
}
i += 1;
try pairs.append(a, .{ .k = body, .v = argv[i] });
}
return .{ .pos = try pos.toOwnedSlice(a), .pairs = try pairs.toOwnedSlice(a), .switches = try sw.toOwnedSlice(a) };
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
