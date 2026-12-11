// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the photos to upload: up to 10 files that are real JPEG or PNG by their first bytes (Marketplace refuses JPEG XL); count the JPEG XL ones so the block reason is exact
// Flo: each file (pm order) > read 12 bytes > kind by magic > keep the JPEG/PNG ones, in order
// I/O: pm data folder + relative paths > Pick (arena owned); read-only
// ===================================================================
const std = @import("std");
pub const Kind = enum { jpeg, png, jxl, othr, gone };
const CF = .{ .maxz = 10 };
// path = the photos to upload joined by '|' ("" = none), take = how many are in it, jxlz = JPEG XL files seen, gone = files missing on disk
pub const Pick = struct { path: []const u8 = "", take: usize = 0, jxlz: usize = 0, gone: usize = 0, seen: usize = 0 };
pub fn kindOf(head: []const u8) Kind { if (head.len >= 3 and head[0] == 0xFF and head[1] == 0xD8 and head[2] == 0xFF) return .jpeg; if (head.len >= 8 and std.mem.eql(u8, head[0..8], "\x89PNG\r\n\x1a\n")) return .png; if (head.len >= 2 and head[0] == 0xFF and head[1] == 0x0A) return .jxl; if (head.len >= 12 and std.mem.eql(u8, head[0..12], "\x00\x00\x00\x0cJXL \x0d\x0a\x87\x0a")) return .jxl; return .othr; }
fn kindAt(iozz: std.Io, path: []const u8) Kind { var file = std.Io.Dir.cwd().openFile(iozz, path, .{}) catch return .gone; defer file.close(iozz); var buff: [12]u8 = undefined; const got = file.readPositionalAll(iozz, &buff, 0) catch return .gone; return kindOf(buff[0..got]); }
pub fn pickOne(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, files: []const []const u8) !Pick { return pickWith(allo, iozz, root, files, "", ""); }
// conv = the niche's px-imag-batc JPEG root ("" = off) + preset name: a JPEG XL photo whose converted JPEG is there counts as that JPEG (<conv>/<preset>/<2 hex>/<hash>.jpg, hash = the file name stem)
fn convAt(allo: std.mem.Allocator, iozz: std.Io, conv: []const u8, chan: []const u8, rela: []const u8) ?[]const u8 { if (conv.len == 0) return null; const base = std.fs.path.basename(rela); const stem = if (std.mem.lastIndexOfScalar(u8, base, '.')) |dd| base[0..dd] else base; if (stem.len < 2) return null; const name = std.fmt.allocPrint(allo, "{s}.jpg", .{stem}) catch return null; const path = std.fs.path.join(allo, &.{ conv, chan, stem[0..2], name }) catch return null; return if (kindAt(iozz, path) == .jpeg) path else null; }
fn keep(allo: std.mem.Allocator, outp: *Pick, path: []const u8) !void { if (outp.take >= CF.maxz) return; outp.path = if (outp.take == 0) path else try std.mem.join(allo, "|", &.{ outp.path, path }); outp.take += 1; }
pub fn pickWith(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, files: []const []const u8, conv: []const u8, chan: []const u8) !Pick { var outp: Pick = .{}; for (files) |rela| { var part: std.ArrayList([]const u8) = .empty; try part.append(allo, root); var iter = std.mem.splitScalar(u8, rela, '/'); while (iter.next()) |one| try part.append(allo, one); const path = try std.fs.path.join(allo, part.items); outp.seen += 1;
switch (kindAt(iozz, path)) { .jpeg, .png => try keep(allo, &outp, path), .jxl => { if (convAt(allo, iozz, conv, chan, rela)) |jpgz| try keep(allo, &outp, jpgz) else outp.jxlz += 1; }, .gone => outp.gone += 1, .othr => {} } } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
