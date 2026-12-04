// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Write one .zip in memory: every file stored as-is, CRC-32, UTF-8 names, fixed date so the same files give the same bytes
// Flo: add() = local header + bytes, remembers the entry > finish() = central directory + end record
// I/O: (name with "/", bytes, unix mode) per file > zip bytes; error.TooBigg past 4 GB or 65535 files
// ===================================================================
const std = @import("std");
const CF = .{ .sigl = 0x04034b50, .sigc = 0x02014b50, .sige = 0x06054b50, .made = (3 << 8) | 20, .vers = 20, .utf8 = 0x0800, .date = 0x0021, .maxi = 0xFFFF, .maxu = 0xFFFF_FFFF };
const Ent = struct { name: []const u8, crc: u32, size: u32, offz: u32, attr: u32 };
pub fn unixAttr(mode: u32) u32 { return (@as(u32, 0o100000) | (mode & 0o777)) << 16; }
fn fit32(num: u64) !u32 { if (num > CF.maxu) return error.TooBigg; return @intCast(num); }
pub const Zipw = struct { allo: std.mem.Allocator, buff: std.ArrayList(u8) = .empty, ents: std.ArrayList(Ent) = .empty,
pub fn init(allo: std.mem.Allocator) Zipw { return .{ .allo = allo }; }
fn p16(self: *Zipw, val: u16) !void { var bts: [2]u8 = undefined; std.mem.writeInt(u16, &bts, val, .little); try self.buff.appendSlice(self.allo, &bts); }
fn p32(self: *Zipw, val: u32) !void { var bts: [4]u8 = undefined; std.mem.writeInt(u32, &bts, val, .little); try self.buff.appendSlice(self.allo, &bts); }
fn comz(self: *Zipw, ent: Ent) !void { try self.p16(CF.vers); try self.p16(CF.utf8); try self.p16(0); try self.p16(0); try self.p16(CF.date); try self.p32(ent.crc); try self.p32(ent.size); try self.p32(ent.size); try self.p16(@intCast(ent.name.len)); }
pub fn add(self: *Zipw, name: []const u8, data: []const u8, attr: u32) !void { if (self.ents.items.len >= CF.maxi) return error.TooBigg; if (name.len == 0 or name.len > 0xFFFF) return error.TooBigg; const ent = Ent{ .name = try self.allo.dupe(u8, name), .crc = std.hash.Crc32.hash(data), .size = try fit32(data.len), .offz = try fit32(self.buff.items.len), .attr = attr }; _ = try fit32(self.buff.items.len + 30 + name.len + data.len); try self.p32(CF.sigl); try self.comz(ent); try self.p16(0); try self.buff.appendSlice(self.allo, ent.name); try self.buff.appendSlice(self.allo, data); try self.ents.append(self.allo, ent); }
pub fn finish(self: *Zipw) ![]const u8 { const cent = try fit32(self.buff.items.len); for (self.ents.items) |ent| { try self.p32(CF.sigc); try self.p16(CF.made); try self.comz(ent); try self.p16(0); try self.p16(0); try self.p16(0); try self.p16(0); try self.p32(ent.attr); try self.p32(ent.offz); try self.buff.appendSlice(self.allo, ent.name); } const csiz = try fit32(self.buff.items.len - cent); const numb: u16 = @intCast(self.ents.items.len); try self.p32(CF.sige); try self.p16(0); try self.p16(0); try self.p16(numb); try self.p16(numb); try self.p32(csiz); try self.p32(cent); try self.p16(0); _ = try fit32(self.buff.items.len); return self.buff.items; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
