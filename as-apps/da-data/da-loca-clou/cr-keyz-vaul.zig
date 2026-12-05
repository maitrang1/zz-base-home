// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Encryption key in the vault dir and its recovery code
// Flo: create key once (never overwrite) > load > code = base32 of key + 4-byte check, groups of 6 > parse code back
// I/O: vault dir (caller) > 32-byte key file cr-keyz-main.bin (0600 on POSIX); recovery text; errors NoKey KeyExists BadKey
// ===================================================================
const std = @import("std"); const builtin = @import("builtin");
const CF = .{ .file = "cr-keyz-main.bin", .abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567", .rawz = 36, .chrs = 58, .grpz = 6 };
pub fn keyPath(allo: std.mem.Allocator, vault: []const u8) ![]u8 { return std.fs.path.join(allo, &.{ vault, CF.file }); }
fn perm() std.Io.File.Permissions { if (builtin.os.tag == .windows) return .default_file; return std.Io.File.Permissions.fromMode(0o600); }
pub fn keyLoad(allo: std.mem.Allocator, iozz: std.Io, vault: []const u8) !?[32]u8 { const path = try keyPath(allo, vault); defer allo.free(path); const raw = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(64)) catch |err| { if (err == error.FileNotFound) return null; return err; }; defer allo.free(raw); if (raw.len != 32) return error.BadKey; var key: [32]u8 = undefined; @memcpy(&key, raw); return key; }
pub fn keyWrite(allo: std.mem.Allocator, iozz: std.Io, vault: []const u8, key: [32]u8) !void { const path = try keyPath(allo, vault); defer allo.free(path); try std.Io.Dir.cwd().createDirPath(iozz, vault); std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = path, .data = &key, .flags = .{ .exclusive = true, .permissions = perm() } }) catch |err| { if (err == error.PathAlreadyExists) return error.KeyExists; return err; }; }
pub fn keyMake(allo: std.mem.Allocator, iozz: std.Io, vault: []const u8) ![32]u8 { var key: [32]u8 = undefined; iozz.random(&key); try keyWrite(allo, iozz, vault, key); return key; }
pub fn codeOf(key: [32]u8) [CF.chrs + 9]u8 { var raw: [CF.rawz]u8 = undefined; @memcpy(raw[0..32], &key); var dig: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(&key, &dig, .{}); @memcpy(raw[32..36], dig[0..4]); var out: [CF.chrs + 9]u8 = undefined; var outi: usize = 0; var acc: u32 = 0; var bits: u32 = 0; var cnt: usize = 0;
for (raw) |byt| { acc = (acc << 8) | byt; bits += 8; while (bits >= 5) { bits -= 5; if (cnt > 0 and cnt % CF.grpz == 0) { out[outi] = '-'; outi += 1; } out[outi] = CF.abc[(acc >> @intCast(bits)) & 31]; outi += 1; cnt += 1; } acc &= (@as(u32, 1) << @intCast(bits)) - 1; }
if (bits > 0) { if (cnt > 0 and cnt % CF.grpz == 0) { out[outi] = '-'; outi += 1; } out[outi] = CF.abc[(acc << @intCast(5 - bits)) & 31]; outi += 1; } std.debug.assert(outi == out.len); return out; }
fn abcIdx(chr: u8) ?u8 { const up = std.ascii.toUpper(chr); for (CF.abc, 0..) |ch2, idx| { if (ch2 == up) return @intCast(idx); } return null; }
pub fn keyFromCode(code: []const u8) ![32]u8 { var raw: [CF.rawz]u8 = undefined; var rawi: usize = 0; var acc: u32 = 0; var bits: u32 = 0; var cnt: usize = 0; for (code) |chr| { if (chr == '-' or chr == ' ' or chr == '\n' or chr == '\r') continue; const val = abcIdx(chr) orelse return error.BadKey; cnt += 1; if (cnt > CF.chrs) return error.BadKey; acc = (acc << 5) | val; bits += 5; if (bits >= 8) { bits -= 8; if (rawi >= CF.rawz) { if ((acc >> @intCast(bits)) & 0xff != 0) return error.BadKey; } else { raw[rawi] = @intCast((acc >> @intCast(bits)) & 0xff); rawi += 1; } acc &= (@as(u32, 1) << @intCast(bits)) - 1; } } if (cnt != CF.chrs or rawi != CF.rawz or acc != 0) return error.BadKey; var key: [32]u8 = undefined; @memcpy(&key, raw[0..32]); var dig: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(&key, &dig, .{}); if (!std.mem.eql(u8, dig[0..4], raw[32..36])) return error.BadKey; return key; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
