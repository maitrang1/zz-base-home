// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Copy one photo file from mb-medi-bund's folder (or its trash mirror once mb moved it) into our store, named by sha256, bytes checked
// Flo: safe hash + path? > ours exists = have > source in mb folder, else in the trash mirror, else miss > read (size cap) > sha256 must match > write <name>.part > rename to <niche>/<h2>/<sha256>.<ext>
// I/O: mb file path (relative, '/') + sha256 hex (caller) > Outc; writes only inside our photo root; sources never
// ===================================================================
const std = @import("std");
const CF = .{ .extm = 8, .tmpx = ".part" };
pub const Kind = enum { copied, have, miss, bad };
pub const Outc = struct { kind: Kind, file: []const u8 = "", byte: i64 = 0, whyz: []const u8 = "" };
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, mbdr: []const u8, mbtr: []const u8, data: []const u8, nich: []const u8, maxb: usize, live: bool };
pub fn hashOk(text: []const u8) bool { if (text.len != 64) return false; for (text) |chr| { if (!std.ascii.isDigit(chr) and (chr < 'a' or chr > 'f')) return false; } return true; }
// mb's relative path: '/' parts, no empty, '.' or '..' part, no '\\' or ':'
pub fn relaOk(text: []const u8) bool { if (text.len == 0 or text[0] == '/' or std.mem.indexOfAny(u8, text, "\\:") != null) return false; var iter = std.mem.splitScalar(u8, text, '/'); while (iter.next()) |part| { if (part.len == 0 or std.mem.eql(u8, part, ".") or std.mem.eql(u8, part, "..")) return false; } return true; }
fn extOf(rela: []const u8) []const u8 { const extz = std.fs.path.extension(rela); if (extz.len < 2 or extz.len > CF.extm + 1) return "bin"; for (extz[1..]) |chr| { if (!std.ascii.isAlphanumeric(chr)) return "bin"; } return extz[1..]; }
fn natv(allo: std.mem.Allocator, base: []const u8, rela: []const u8) ![]const u8 { const copy = try allo.dupe(u8, rela); std.mem.replaceScalar(u8, copy, '/', std.fs.path.sep); return std.fs.path.join(allo, &.{ base, copy }); }
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
pub fn ourRela(allo: std.mem.Allocator, nich: []const u8, hash: []const u8, mbrl: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}/{s}/{s}.{s}", .{ nich, hash[0..2], hash, extOf(mbrl) }); }
pub fn copyOne(c: Ctx, mbrl: []const u8, hash: []const u8) !Outc { if (!hashOk(hash) or !relaOk(mbrl)) return .{ .kind = .bad, .whyz = "name" }; const rela = try ourRela(c.allo, c.nich, hash, mbrl); const dest = try natv(c.allo, c.data, rela); if (fileHas(c.iozz, dest)) return .{ .kind = .have, .file = rela };
const one = try natv(c.allo, c.mbdr, mbrl); const two = try natv(c.allo, c.mbtr, mbrl); const srcz = if (fileHas(c.iozz, one)) one else if (fileHas(c.iozz, two)) two else return .{ .kind = .miss, .whyz = "gone" }; if (!c.live) return .{ .kind = .copied, .file = rela };
const byte = std.Io.Dir.cwd().readFileAlloc(c.iozz, srcz, c.allo, .limited(c.maxb)) catch |err3| { if (err3 == error.StreamTooLong) return .{ .kind = .bad, .whyz = "size" }; return .{ .kind = .miss, .whyz = "read" }; }; var sumz: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(byte, &sumz, .{}); const hexz = std.fmt.bytesToHex(sumz, .lower); if (!std.mem.eql(u8, &hexz, hash)) return .{ .kind = .bad, .whyz = "hash" };
try std.Io.Dir.cwd().createDirPath(c.iozz, std.fs.path.dirname(dest) orelse "."); const temp = try std.fmt.allocPrint(c.allo, "{s}{s}", .{ dest, CF.tmpx }); try std.Io.Dir.cwd().writeFile(c.iozz, .{ .sub_path = temp, .data = byte }); try std.Io.Dir.rename(std.Io.Dir.cwd(), temp, std.Io.Dir.cwd(), dest, c.iozz); return .{ .kind = .copied, .file = rela, .byte = @intCast(byte.len) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
