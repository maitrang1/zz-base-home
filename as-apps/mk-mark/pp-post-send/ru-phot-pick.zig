// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the photos to upload: up to 10 files that are real JPEG or PNG by their first bytes (Marketplace refuses JPEG XL); count the JPEG XL ones so the block reason is exact
// Flo: each file (pm order; a .jxl name tries its .jpg first) > read 12 bytes > kind by magic > keep the JPEG/PNG ones, in order
// I/O: mb-medi-bund data folder + relative paths > Pick (arena owned); read-only
// ===================================================================
const std = @import("std");
pub const Kind = enum { jpeg, png, jxl, othr, gone };
const CF = .{ .maxz = 10 };
// path = the photos to upload joined by '|' ("" = none), take = how many are in it, jxlz = JPEG XL files still on disk (mb could not convert them yet), lost = comma list of sha256 (file name stems) of purged .jxl / .jpg / .png files (worth downloading again)
pub const Pick = struct { path: []const u8 = "", take: usize = 0, jxlz: usize = 0, lost: []const u8 = "", seen: usize = 0 };
pub fn kindOf(head: []const u8) Kind { if (head.len >= 3 and head[0] == 0xFF and head[1] == 0xD8 and head[2] == 0xFF) return .jpeg; if (head.len >= 8 and std.mem.eql(u8, head[0..8], "\x89PNG\r\n\x1a\n")) return .png; if (head.len >= 2 and head[0] == 0xFF and head[1] == 0x0A) return .jxl; if (head.len >= 12 and std.mem.eql(u8, head[0..12], "\x00\x00\x00\x0cJXL \x0d\x0a\x87\x0a")) return .jxl; return .othr; }
fn kindAt(iozz: std.Io, path: []const u8) Kind { var file = std.Io.Dir.cwd().openFile(iozz, path, .{}) catch return .gone; defer file.close(iozz); var buff: [12]u8 = undefined; const got = file.readPositionalAll(iozz, &buff, 0) catch return .gone; return kindOf(buff[0..got]); }
fn keep(allo: std.mem.Allocator, outp: *Pick, path: []const u8) !void { if (outp.take >= CF.maxz) return; outp.path = if (outp.take == 0) path else try std.mem.join(allo, "|", &.{ outp.path, path }); outp.take += 1; }
pub fn pickOne(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, files: []const []const u8) !Pick { var outp: Pick = .{}; for (files) |rela| { var part: std.ArrayList([]const u8) = .empty; try part.append(allo, root); var iter = std.mem.splitScalar(u8, rela, '/'); while (iter.next()) |one| try part.append(allo, one); const path = try std.fs.path.join(allo, part.items); outp.seen += 1;
// mb keeps a downloaded JPEG XL as <same name>.jpg, so a .jxl path is looked up there first
var real: []const u8 = path; var kind: Kind = .gone; if (std.mem.endsWith(u8, path, ".jxl")) { real = try std.mem.concat(allo, u8, &.{ path[0 .. path.len - 4], ".jpg" }); kind = kindAt(iozz, real); } if (kind == .gone) { real = path; kind = kindAt(iozz, path); }
switch (kind) { .jpeg, .png => try keep(allo, &outp, real), .jxl => outp.jxlz += 1, .gone => if (std.mem.endsWith(u8, rela, ".jxl") or std.mem.endsWith(u8, rela, ".jpg") or std.mem.endsWith(u8, rela, ".png")) { const hash = std.fs.path.stem(path); outp.lost = if (outp.lost.len == 0) hash else try std.mem.join(allo, ",", &.{ outp.lost, hash }); }, .othr => {} } } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
