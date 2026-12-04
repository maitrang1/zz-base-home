// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the secret scan
// Flo: each rule hit > fakes and short values pass > binary skipped > value never printed
// I/O: text > Find list
// ===================================================================
const std = @import("std"); const scan = @import("ru-pack-scan.zig"); const eq = std.testing.expectEqual; const eqs = std.testing.expectEqualStrings;
fn cnt(text: []const u8) !usize { const aa = std.heap.page_allocator; var arez = std.heap.ArenaAllocator.init(aa); defer arez.deinit(); return (try scan.scanText(arez.allocator(), .{}, "f.txt", text)).len; }
test "real-looking values are found" { try eq(@as(usize, 1), try cnt("cfApiToken: \"abcd1234efgh5678ijkl\"")); try eq(@as(usize, 1), try cnt("password = Sup3rS3cretValue99")); try eq(@as(usize, 1), try cnt("key AKIAIOSFODNN7EXAMPLQ end")); try eq(@as(usize, 1), try cnt("x ghp_abcdefghijklmnopqrstuvwx")); try eq(@as(usize, 1), try cnt("-----BEGIN RSA PRIVATE KEY-----")); try eq(@as(usize, 2), try cnt("line one\ntoken=abcdef0123456789abcdef\nok\nsecret: zzzz9999zzzz9999zzzz")); }
test "fake samples, short values and plain words pass" { try eq(@as(usize, 0), try cnt("token: \"your-token-here-1234567890\"")); try eq(@as(usize, 0), try cnt("api_key = <paste key 1234567890123456>")); try eq(@as(usize, 0), try cnt("password: abc123")); try eq(@as(usize, 0), try cnt("token: description_only_letters_here")); try eq(@as(usize, 0), try cnt("The secret of speed is a short path.")); try eq(@as(usize, 0), try cnt("")); }
test "binary is not scanned; findings carry path, line and rule only" { try eq(@as(usize, 0), try cnt("\x00\x01 token: abcd1234efgh5678ijkl")); var arez = std.heap.ArenaAllocator.init(std.testing.allocator); defer arez.deinit(); const fnd = try scan.scanText(arez.allocator(), .{}, "cfg/a.txt", "a\ntoken: abcd1234efgh5678ijkl\n"); try eq(@as(usize, 1), fnd.len); try eq(@as(u32, 2), fnd[0].line); try eqs("cfg/a.txt", fnd[0].rela); try std.testing.expect(std.mem.find(u8, fnd[0].rule, "abcd1234") == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
