// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Encrypt and decrypt one segment (XChaCha20-Poly1305)
// Flo: seal: magic + random nonce + cipher + tag, file name bound as extra data | open: check magic > decrypt > plain
// I/O: key, leaf file name, plain bytes (caller) > packed bytes (ZSG1 | nonce 24 | cipher | tag 16); errors BadSegment Corrupt
// ===================================================================
const std = @import("std"); const Aead = std.crypto.aead.chacha_poly.XChaCha20Poly1305;
const CF = .{ .magi = "ZSG1", .nonz = 24, .tagz = 16 };
pub const over: usize = CF.magi.len + CF.nonz + CF.tagz;
fn adOf(buff: []u8, leaf: []const u8) []const u8 { @memcpy(buff[0..CF.magi.len], CF.magi); const lenz = @min(leaf.len, buff.len - CF.magi.len); @memcpy(buff[CF.magi.len .. CF.magi.len + lenz], leaf[0..lenz]); return buff[0 .. CF.magi.len + lenz]; }
pub fn seal(allo: std.mem.Allocator, iozz: std.Io, key: [32]u8, leaf: []const u8, plain: []const u8) ![]u8 { const out = try allo.alloc(u8, over + plain.len); errdefer allo.free(out); @memcpy(out[0..CF.magi.len], CF.magi); var nonz: [CF.nonz]u8 = undefined; iozz.random(&nonz); @memcpy(out[CF.magi.len .. CF.magi.len + CF.nonz], &nonz); var adb: [320]u8 = undefined; const ad = adOf(&adb, leaf); const cip = out[CF.magi.len + CF.nonz .. CF.magi.len + CF.nonz + plain.len]; var tag: [CF.tagz]u8 = undefined; Aead.encrypt(cip, &tag, plain, ad, nonz, key); @memcpy(out[out.len - CF.tagz ..], &tag); return out; }
pub fn open(allo: std.mem.Allocator, key: [32]u8, leaf: []const u8, packed_: []const u8) ![]u8 { if (packed_.len < over or !std.mem.eql(u8, packed_[0..CF.magi.len], CF.magi)) return error.BadSegment; var nonz: [CF.nonz]u8 = undefined; @memcpy(&nonz, packed_[CF.magi.len .. CF.magi.len + CF.nonz]); var tag: [CF.tagz]u8 = undefined; @memcpy(&tag, packed_[packed_.len - CF.tagz ..]); const cip = packed_[CF.magi.len + CF.nonz .. packed_.len - CF.tagz]; const out = try allo.alloc(u8, cip.len); errdefer allo.free(out); var adb: [320]u8 = undefined; const ad = adOf(&adb, leaf); Aead.decrypt(out, cip, tag, ad, nonz, key) catch return error.Corrupt; return out; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
