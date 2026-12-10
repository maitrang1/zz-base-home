// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the pure rule helpers: pattern fit, never-moved names, trash target with the path kept, clash names, local time stamp
// Flo: fixed inputs > nameFits / keepHard / trshPath / clashName / stampOf > expected values
// I/O: none (pure)
// Run: zig build test -Dfile=ru-rule-matc-test.zig
// ===================================================================
const std = @import("std"); const rm = @import("ru-rule-matc.zig"); const tt = std.testing; const es = tt.expectEqualStrings;
test "nameFits: *, suffix, prefix, both, exact, case, too short" { try tt.expect(rm.nameFits("*", "a.jpg")); try tt.expect(rm.nameFits("*.jpg", "A.JPG")); try tt.expect(!rm.nameFits("*.jpg", "a.jpeg")); try tt.expect(rm.nameFits("log-*", "log-2026.txt")); try tt.expect(!rm.nameFits("log-*", "xlog-1")); try tt.expect(rm.nameFits("a*z", "az")); try tt.expect(!rm.nameFits("ab*ba", "aba")); try tt.expect(rm.nameFits("x.txt", "X.txt")); try tt.expect(!rm.nameFits("x.txt", "x.txt.bak")); }
test "keepHard: live SQLite files and locks never move; look-alikes do" { for ([_][]const u8{ "a.db", "a.DB", "a.db-wal", "a.db-shm", "a.db-journal", "a.sqlite", "a.sqlite3", "run.lock" }) |one| try tt.expect(rm.keepHard(one)); for ([_][]const u8{ "a.dbx", "db.txt", "a.db.bak", "lock.txt", "a.jpg" }) |one| try tt.expect(!rm.keepHard(one)); }
test "trshPath keeps the data root name, the fold parts and the relative path; clash names keep the extension" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const sepz = std.fs.path.sep_str; const sub = "s" ++ sepz ++ "x.jpg"; try es("/t" ++ sepz ++ ".zz-base-part" ++ sepz ++ "a" ++ sepz ++ "b" ++ sepz ++ sub, try rm.trshPath(aa, "/t", "/h/.zz-base-part", "a/b", sub));
try es("d/x_261209_093000.jpg", try rm.clashName(aa, "d/x.jpg", "261209_093000", 1)); try es("d/x_S-2.jpg", try rm.clashName(aa, "d/x.jpg", "S", 2)); try es("d/noext_S", try rm.clashName(aa, "d/noext", "S", 0)); try es("d/.env_S-3", try rm.clashName(aa, "d/.env", "S", 3)); try es("a.b_S.c", try rm.clashName(aa, "a.b.c", "S", 1)); }
test "stampOf: yyMMdd_HHmmss in local time" { var buff: [13]u8 = undefined; try es("700101_000000", rm.stampOf(&buff, 0, 0)); try es("261130_005320", rm.stampOf(&buff, 1_796_000_000_000, 0)); try es("261130_075320", rm.stampOf(&buff, 1_796_000_000_000, 420)); try es("700101_000000", rm.stampOf(&buff, 0, -300)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
