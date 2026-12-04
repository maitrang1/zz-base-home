// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fixture: fake JPG and PNG bytes, any size
// Flo: real header (PNG IHDR, JPEG APP0 + SOF) with the asked pixels > zero padding to the asked byte size
// I/O: tests only; returns bytes owned by the caller's allocator
// Run: used by ru-phot-chek-test.zig and the send and exe tests
// ===================================================================
const std = @import("std");
pub const KB12: usize = 12288;
pub fn junk(allo: std.mem.Allocator, size: usize) ![]u8 { const outp = try allo.alloc(u8, size); @memset(outp, 'x'); return outp; }
pub fn png(allo: std.mem.Allocator, widt: u32, heig: u32, size: usize) ![]u8 { const outp = try allo.alloc(u8, @max(size, 24)); @memset(outp, 0); @memcpy(outp[0..8], "\x89PNG\r\n\x1a\n"); std.mem.writeInt(u32, outp[8..12], 13, .big); @memcpy(outp[12..16], "IHDR"); std.mem.writeInt(u32, outp[16..20], widt, .big); std.mem.writeInt(u32, outp[20..24], heig, .big); return outp; }
fn sofz(outp: []u8, at: usize, mark: u8, widt: u16, heig: u16) usize { const segm = [_]u8{ 0xFF, mark, 0x00, 0x11, 0x08 }; @memcpy(outp[at .. at + 5], &segm); std.mem.writeInt(u16, outp[at + 5 ..][0..2], heig, .big); std.mem.writeInt(u16, outp[at + 7 ..][0..2], widt, .big); outp[at + 9] = 3; return at + 19; }
pub fn jpg(allo: std.mem.Allocator, widt: u16, heig: u16, size: usize) ![]u8 { return jpgDeep(allo, widt, heig, size, 0, 0xC0); }
pub fn jpgDeep(allo: std.mem.Allocator, widt: u16, heig: u16, size: usize, apps: usize, mark: u8) ![]u8 { const need = 2 + 18 + apps * 65537 + 4 + 19; const outp = try allo.alloc(u8, @max(size, need)); @memset(outp, 0); outp[0] = 0xFF; outp[1] = 0xD8; const app0 = [_]u8{ 0xFF, 0xE0, 0x00, 0x10, 'J', 'F', 'I', 'F', 0, 1, 1, 0, 0, 1, 0, 1, 0, 0 }; @memcpy(outp[2..20], &app0); var at: usize = 20; var indx: usize = 0; while (indx < apps) : (indx += 1) { outp[at] = 0xFF; outp[at + 1] = 0xE1; std.mem.writeInt(u16, outp[at + 2 ..][0..2], 0xFFFF, .big); at += 65537; } outp[at] = 0xFF; outp[at + 1] = 0xFF; outp[at + 2] = 0xFF; outp[at + 3] = 0xFF; _ = sofz(outp, at + 2, mark, widt, heig); return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
