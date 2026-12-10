// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Small stored-entry zip writer and reader
// Flo: write: per entry local header + bytes, then central directory + end record (sizes checked against 4 GB) ; read: end record > central directory > each entry (stored only, CRC checked, size capped)
// I/O: arena, entries (name, bytes) / zip bytes, per-entry size cap > zip bytes / entries
// ===================================================================
pub const std = @import("std");
pub const fa = @import("fs-file-atom.zig");
pub const CF = .{ .dos_date = @as(u16, 0x21), .dos_time = @as(u16, 0), .ver = @as(u16, 20), .utf8 = @as(u16, 0x0800), .max_entries = @as(usize, 65535) };
pub const Entry = struct { name: []const u8, data: []const u8 };
pub const ZipErro = error{ ZipTooBig, NotZip, BadEntry, Compressed, BadCrc, EntryTooBig, Duplicate };
pub fn fit32(n: usize) !u32 {
if (n > std.math.maxInt(u32)) return ZipErro.ZipTooBig;
return @intCast(n);
}
pub fn put16(out: *std.ArrayListUnmanaged(u8), a: std.mem.Allocator, v: u16) !void {
var b: [2]u8 = undefined;
std.mem.writeInt(u16, &b, v, .little);
try out.appendSlice(a, &b);
}
pub fn put32(out: *std.ArrayListUnmanaged(u8), a: std.mem.Allocator, v: u32) !void {
var b: [4]u8 = undefined;
std.mem.writeInt(u32, &b, v, .little);
try out.appendSlice(a, &b);
}
pub fn write(a: std.mem.Allocator, entries: []const Entry) ![]u8 {
if (entries.len > CF.max_entries) return ZipErro.ZipTooBig;
var out: std.ArrayListUnmanaged(u8) = .empty;
var cdir: std.ArrayListUnmanaged(u8) = .empty;
for (entries) |e| {
const crc = std.hash.Crc32.hash(e.data);
const off = try fit32(out.items.len);
const size = try fit32(e.data.len);
if (e.name.len > std.math.maxInt(u16)) return ZipErro.ZipTooBig;
const nl: u16 = @intCast(e.name.len);
try put32(&out, a, 0x04034b50);
try put16(&out, a, CF.ver);
try put16(&out, a, CF.utf8);
try put16(&out, a, 0);
try put16(&out, a, CF.dos_time);
try put16(&out, a, CF.dos_date);
try put32(&out, a, crc);
try put32(&out, a, size);
try put32(&out, a, size);
try put16(&out, a, nl);
try put16(&out, a, 0);
try out.appendSlice(a, e.name);
try out.appendSlice(a, e.data);
try put32(&cdir, a, 0x02014b50);
try put16(&cdir, a, CF.ver);
try put16(&cdir, a, CF.ver);
try put16(&cdir, a, CF.utf8);
try put16(&cdir, a, 0);
try put16(&cdir, a, CF.dos_time);
try put16(&cdir, a, CF.dos_date);
try put32(&cdir, a, crc);
try put32(&cdir, a, size);
try put32(&cdir, a, size);
try put16(&cdir, a, nl);
try put16(&cdir, a, 0);
try put16(&cdir, a, 0);
try put16(&cdir, a, 0);
try put16(&cdir, a, 0);
try put32(&cdir, a, 0);
try put32(&cdir, a, off);
try cdir.appendSlice(a, e.name);
}
const cd_off = try fit32(out.items.len);
const cd_size = try fit32(cdir.items.len);
try out.appendSlice(a, cdir.items);
const n: u16 = @intCast(entries.len);
try put32(&out, a, 0x06054b50);
try put16(&out, a, 0);
try put16(&out, a, 0);
try put16(&out, a, n);
try put16(&out, a, n);
try put32(&out, a, cd_size);
try put32(&out, a, cd_off);
try put16(&out, a, 0);
return out.toOwnedSlice(a);
}
pub fn rd16(b: []const u8, at: usize) !u16 {
if (at + 2 > b.len) return ZipErro.NotZip;
return std.mem.readInt(u16, b[at..][0..2], .little);
}
pub fn rd32(b: []const u8, at: usize) !u32 {
if (at + 4 > b.len) return ZipErro.NotZip;
return std.mem.readInt(u32, b[at..][0..4], .little);
}
pub fn read(a: std.mem.Allocator, zip: []const u8, max_entry: usize) ![]Entry {
if (zip.len < 22) return ZipErro.NotZip;
var eocd: usize = zip.len - 22;
while (true) {
if (try rd32(zip, eocd) == 0x06054b50) break;
if (eocd == 0 or zip.len - eocd > 22 + 65535) return ZipErro.NotZip;
eocd -= 1;
}
const count = try rd16(zip, eocd + 10);
var p: usize = try rd32(zip, eocd + 16);
var out: std.ArrayListUnmanaged(Entry) = .empty;
var seen: std.StringHashMapUnmanaged(void) = .empty;
var i: usize = 0;
while (i < count) : (i += 1) {
if (try rd32(zip, p) != 0x02014b50) return ZipErro.NotZip;
const method = try rd16(zip, p + 10);
const crc = try rd32(zip, p + 16);
const csize = try rd32(zip, p + 20);
const usize_ = try rd32(zip, p + 24);
const nl = try rd16(zip, p + 28);
const xl = try rd16(zip, p + 30);
const cl = try rd16(zip, p + 32);
const loc = try rd32(zip, p + 42);
if (p + 46 + nl > zip.len) return ZipErro.NotZip;
const name = zip[p + 46 .. p + 46 + nl];
p += 46 + @as(usize, nl) + xl + cl;
if (name.len > 0 and name[name.len - 1] == '/') continue;
if (!fa.relSafe(name)) return ZipErro.BadEntry;
if (method != 0) return ZipErro.Compressed;
if (csize != usize_ or usize_ >= max_entry) return ZipErro.EntryTooBig;
const low = try std.ascii.allocLowerString(a, name);
if ((try seen.getOrPut(a, low)).found_existing) return ZipErro.Duplicate;
if (try rd32(zip, loc) != 0x04034b50) return ZipErro.NotZip;
const lnl = try rd16(zip, loc + 26);
const lxl = try rd16(zip, loc + 28);
const start = @as(usize, loc) + 30 + lnl + lxl;
if (start + usize_ > zip.len) return ZipErro.NotZip;
const data = zip[start .. start + usize_];
if (std.hash.Crc32.hash(data) != crc) return ZipErro.BadCrc;
try out.append(a, .{ .name = name, .data = data });
}
return out.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
