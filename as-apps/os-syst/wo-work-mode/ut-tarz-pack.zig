// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pack and unpack the vault bundle as ustar tar
// Flo: pack: header per file (name or prefix split, mode 0600, mtime) > data > pad > two zero blocks | unpack: check sum > safe path > slice data
// I/O: []Entr <> tar bytes (readable by any OS tar); bad sum, size or path = error, never a partial guess
// ===================================================================
const std = @import("std");
const CF = .{ .blok = 512, .namz = 100, .prez = 155, .mode = "0000600", .magi = "ustar\x00", .vers = "00" };
pub const Erro = error{ PathLong, BadTar, BadPath };
pub const Entr = struct { path: []const u8, mtim: i64, data: []const u8 };
pub fn pathSafe(path: []const u8) bool {
if (path.len == 0 or path[0] == '/' or std.mem.indexOfScalar(u8, path, '\\') != null or std.mem.indexOfScalar(u8, path, 0) != null or std.mem.indexOfScalar(u8, path, ':') != null) return false;
var iter = std.mem.splitScalar(u8, path, '/');
while (iter.next()) |part| { if (part.len == 0 or std.mem.eql(u8, part, ".") or std.mem.eql(u8, part, "..")) return false; }
return if (splitPath(path)) |_| true else |_| false;
}
fn octPut(dest: []u8, valz: u64) void {
@memset(dest, '0');
dest[dest.len - 1] = 0;
var rest = valz;
var indx = dest.len - 1;
while (indx > 0 and rest > 0) { indx -= 1; dest[indx] = @intCast('0' + (rest & 7)); rest >>= 3; }
}
fn octGet(field: []const u8) !u64 {
const text = std.mem.trim(u8, field, " \x00");
if (text.len == 0) return 0;
return std.fmt.parseInt(u64, text, 8) catch Erro.BadTar;
}
fn splitPath(path: []const u8) !struct { pref: []const u8, name: []const u8 } {
if (path.len <= CF.namz) return .{ .pref = "", .name = path };
var indx: usize = path.len;
while (indx > 0) { indx -= 1; if (path[indx] != '/') continue; if (indx <= CF.prez and path.len - indx - 1 <= CF.namz and path.len - indx - 1 > 0) return .{ .pref = path[0..indx], .name = path[indx + 1 ..] }; }
return Erro.PathLong;
}
fn headMake(head: *[CF.blok]u8, entr: Entr) !void {
@memset(head, 0);
const part = try splitPath(entr.path);
@memcpy(head[0..part.name.len], part.name);
@memcpy(head[100 .. 100 + CF.mode.len], CF.mode);
octPut(head[108..116], 0);
octPut(head[116..124], 0);
octPut(head[124..136], entr.data.len);
octPut(head[136..148], @intCast(@max(entr.mtim, 0)));
head[156] = '0';
@memcpy(head[257..263], CF.magi);
@memcpy(head[263..265], CF.vers);
@memcpy(head[345 .. 345 + part.pref.len], part.pref);
@memset(head[148..156], ' ');
var summ: u64 = 0;
for (head) |byte| summ += byte;
octPut(head[148..155], summ);
head[155] = ' ';
}
pub fn pack(allo: std.mem.Allocator, entrs: []const Entr) ![]u8 {
var outz: std.ArrayList(u8) = .empty;
var head: [CF.blok]u8 = undefined;
for (entrs) |entr| {
if (!pathSafe(entr.path)) return Erro.BadPath;
try headMake(&head, entr);
try outz.appendSlice(allo, &head);
try outz.appendSlice(allo, entr.data);
const padz = (CF.blok - entr.data.len % CF.blok) % CF.blok;
try outz.appendNTimes(allo, 0, padz);
}
try outz.appendNTimes(allo, 0, CF.blok * 2);
return outz.toOwnedSlice(allo);
}
fn sumOkay(head: []const u8) !bool {
const want = try octGet(head[148..156]);
var summ: u64 = 0;
for (head, 0..) |byte, indx| summ += if (indx >= 148 and indx < 156) ' ' else byte;
return summ == want;
}
pub fn unpack(allo: std.mem.Allocator, data: []const u8) ![]Entr {
var outz: std.ArrayList(Entr) = .empty;
var offs: usize = 0;
while (true) {
if (offs + CF.blok > data.len) return Erro.BadTar;
const head = data[offs .. offs + CF.blok];
if (std.mem.allEqual(u8, head, 0)) break;
if (!(try sumOkay(head))) return Erro.BadTar;
const sz64 = try octGet(head[124..136]);
if (sz64 > data.len) return Erro.BadTar;
const size: usize = @intCast(sz64);
const body = offs + CF.blok;
if (body + size > data.len) return Erro.BadTar;
const kind = head[156];
if (kind == '0' or kind == 0) {
const name = std.mem.sliceTo(head[0..100], 0);
const pref = if (std.mem.eql(u8, head[257..262], "ustar")) std.mem.sliceTo(head[345..500], 0) else "";
const path = if (pref.len > 0) try std.mem.concat(allo, u8, &.{ pref, "/", name }) else try allo.dupe(u8, name);
if (!pathSafe(path)) return Erro.BadPath;
const mtim: i64 = @intCast(@min(try octGet(head[136..148]), std.math.maxInt(i64)));
try outz.append(allo, .{ .path = path, .mtim = mtim, .data = data[body .. body + size] });
}
offs = body + size + (CF.blok - size % CF.blok) % CF.blok;
}
return outz.toOwnedSlice(allo);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
