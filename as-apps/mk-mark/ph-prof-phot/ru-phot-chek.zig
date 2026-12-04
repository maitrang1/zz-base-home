// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Photo file checks: format, bytes, pixels
// Flo: stat size > read the head > PNG IHDR or JPEG SOF marker > width + height > Google size and pixel rules
// I/O: bytes or file path + Conf (caller) > Info (kind, width, height) or a plain problem text
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .head = 262144, .pngs = "\x89PNG\r\n\x1a\n" };
pub const Kind = enum { jpg, png };
pub const Info = struct { kind: Kind, widt: u32, heig: u32 };
pub const Seen = struct { size: u64, info: ?Info };
fn beU16(byte: []const u8) u32 { return std.mem.readInt(u16, byte[0..2], .big); }
fn pngInfo(byte: []const u8) ?Info { if (byte.len < 24 or !std.mem.eql(u8, byte[0..8], CF.pngs) or !std.mem.eql(u8, byte[12..16], "IHDR")) return null; return .{ .kind = .png, .widt = std.mem.readInt(u32, byte[16..20], .big), .heig = std.mem.readInt(u32, byte[20..24], .big) }; }
fn sofMark(mark: u8) bool { return mark >= 0xC0 and mark <= 0xCF and mark != 0xC4 and mark != 0xC8 and mark != 0xCC; }
fn jpgInfo(byte: []const u8) ?Info { if (byte.len < 4 or byte[0] != 0xFF or byte[1] != 0xD8) return null; var indx: usize = 2; while (indx < byte.len) { if (byte[indx] != 0xFF) return null; var next = indx + 1; while (next < byte.len and byte[next] == 0xFF) next += 1; if (next >= byte.len) return null; const mark = byte[next]; indx = next + 1; if (mark == 0x01 or (mark >= 0xD0 and mark <= 0xD8)) continue; if (mark == 0xD9 or mark == 0xDA) return null; if (indx + 2 > byte.len) return null; const segl = beU16(byte[indx..]); if (segl < 2) return null;
if (sofMark(mark)) { if (indx + 7 > byte.len) return null; return .{ .kind = .jpg, .heig = beU16(byte[indx + 3 ..]), .widt = beU16(byte[indx + 5 ..]) }; } indx += segl; } return null; }
pub fn sniff(byte: []const u8) ?Info { return pngInfo(byte) orelse jpgInfo(byte); }
pub fn ctypOf(kind: Kind) []const u8 { return if (kind == .png) "image/png" else "image/jpeg"; }
pub fn extOf(kind: Kind) []const u8 { return if (kind == .png) "png" else "jpg"; }
pub fn infoChek(conf: cfgz.Conf, size: u64, info: ?Info) ?[]const u8 { if (size < conf.size_byte_minz) return "photo is smaller than size_byte_minz (Google needs 10 KB or more)"; if (size > conf.size_byte_maxz) return "photo is bigger than size_byte_maxz (Google allows 5 MB)"; const seen = info orelse return "photo is not a readable JPG or PNG"; if (seen.widt < conf.dims_pixe_minz or seen.heig < conf.dims_pixe_minz) return "photo is under dims_pixe_minz pixels on a side (Google needs 250 x 250)"; return null; }
pub fn look(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Seen { var file = try std.Io.Dir.cwd().openFile(iozz, path, .{}); defer file.close(iozz); const size = try file.length(iozz); const want: usize = @intCast(@min(size, CF.head)); const head = try allo.alloc(u8, want); defer allo.free(head); const got = try file.readPositionalAll(iozz, head, 0); if (sniff(head[0..got])) |info| return .{ .size = size, .info = info }; if (size <= CF.head or size > 5242880) return .{ .size = size, .info = null }; const full = try allo.alloc(u8, @intCast(size)); defer allo.free(full); const all2 = try file.readPositionalAll(iozz, full, 0); return .{ .size = size, .info = sniff(full[0..all2]) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
