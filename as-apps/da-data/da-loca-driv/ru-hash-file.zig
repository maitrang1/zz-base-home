// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Hash a file in one pass: sha256 for change checks, md5 for Drive
// Flo: open > read 64 KB blocks at a position > feed both hashes > hex digests + byte count
// I/O: file path (caller) > Sums (sha hex 64, md5 hex 32, size); a read range for chunked upload
// ===================================================================
const std = @import("std");
const CF = .{ .blok = 65536 };
pub const Sums = struct { sha: [64]u8, md5: [32]u8, size: u64 };
pub fn hashFile(iozz: std.Io, path: []const u8) !Sums { var file = try std.Io.Dir.cwd().openFile(iozz, path, .{}); defer file.close(iozz); var shaz = std.crypto.hash.sha2.Sha256.init(.{}); var md5z = std.crypto.hash.Md5.init(.{}); var buf: [CF.blok]u8 = undefined; var offs: u64 = 0; while (true) { const got = try file.readPositional(iozz, &.{&buf}, offs); if (got == 0) break; shaz.update(buf[0..got]); md5z.update(buf[0..got]); offs += got; } var sdig: [32]u8 = undefined; shaz.final(&sdig); var mdig: [16]u8 = undefined; md5z.final(&mdig); return .{ .sha = std.fmt.bytesToHex(sdig, .lower), .md5 = std.fmt.bytesToHex(mdig, .lower), .size = offs }; }
pub fn hashData(data: []const u8) Sums { var sdig: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(data, &sdig, .{}); var mdig: [16]u8 = undefined; std.crypto.hash.Md5.hash(data, &mdig, .{}); return .{ .sha = std.fmt.bytesToHex(sdig, .lower), .md5 = std.fmt.bytesToHex(mdig, .lower), .size = data.len }; }
pub fn readPart(allo: std.mem.Allocator, iozz: std.Io, path: []const u8, offs: u64, size: usize) ![]u8 { var file = try std.Io.Dir.cwd().openFile(iozz, path, .{}); defer file.close(iozz); const out = try allo.alloc(u8, size); var have: usize = 0; while (have < size) { const got = try file.readPositional(iozz, &.{out[have..]}, offs + have); if (got == 0) return error.FileChanged; have += got; } return out; }
pub fn akeyOf(src: []const u8, rel: []const u8) [32]u8 { var shaz = std.crypto.hash.sha2.Sha256.init(.{}); shaz.update(src); shaz.update("\x00"); shaz.update(rel); var dig: [32]u8 = undefined; shaz.final(&dig); return std.fmt.bytesToHex(dig[0..16].*, .lower); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
