// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the whole-path boundary rules
// Flo: byte before > byte after > combined match check > bare-name parent tail
// I/O: none > pass or fail
// Run: zig build test --build-file E:\zz-base-home\as-apps\os-syst\rr-name-upda\build.zig
// ===================================================================
const std = @import("std");
const boun = @import("ut-path-boun.zig");
test "before: start of text is fine" { try std.testing.expect(boun.okBefore(.fwds, "/a/old", 0)); }
test "before: name chars, dot and slashes block a plain match" {
try std.testing.expect(!boun.okBefore(.fwds, "x/a/old", 1));
try std.testing.expect(!boun.okBefore(.fwds, "1/a/old", 1));
try std.testing.expect(!boun.okBefore(.fwds, "_/a/old", 1));
try std.testing.expect(!boun.okBefore(.fwds, "-/a/old", 1));
try std.testing.expect(!boun.okBefore(.rela, "./../old", 2));
try std.testing.expect(!boun.okBefore(.fwds, ".old", 1));
try std.testing.expect(!boun.okBefore(.rela, "a/../old", 5));
try std.testing.expect(!boun.okBefore(.rela, "a\\..\\old", 5));
}
test "before: quotes, space, equals, colon and brackets allow a match" {
const chrs = "\"' =:([,;\t\n";
for (chrs) |chr| {
const text = [_]u8{ chr, '/', 'a' };
try std.testing.expect(boun.okBefore(.fwds, &text, 1));
}
}
test "before: a url form only needs a non-alphanumeric before it" {
try std.testing.expect(boun.okBefore(.urlz, "(file:///a", 1));
try std.testing.expect(boun.okBefore(.urlz, "/file:///a", 1));
try std.testing.expect(!boun.okBefore(.urlz, "xfile:///a", 1));
}
test "after: end of text and child separators are fine" {
try std.testing.expect(boun.okAfter("/a/old", 6));
try std.testing.expect(boun.okAfter("/a/old/x", 6));
try std.testing.expect(boun.okAfter("/a/old\\x", 6));
}
test "after: name chars block (old2, old_x, old-x)" {
try std.testing.expect(!boun.okAfter("/a/old2", 6));
try std.testing.expect(!boun.okAfter("/a/olde", 6));
try std.testing.expect(!boun.okAfter("/a/old_x", 6));
try std.testing.expect(!boun.okAfter("/a/old-x", 6));
}
test "after: a dot joined to a name char blocks, a sentence dot allows" {
try std.testing.expect(!boun.okAfter("/a/old.txt", 6));
try std.testing.expect(!boun.okAfter("/a/old._", 6));
try std.testing.expect(boun.okAfter("/a/old. next", 6));
try std.testing.expect(boun.okAfter("/a/old.", 6));
try std.testing.expect(boun.okAfter("/a/old..", 6));
}
test "after: quotes, space, semicolon, colon, brackets allow" {
const chrs = "\"' ;:)],\r\n\t";
for (chrs) |chr| {
const text = [_]u8{ 'o', chr };
try std.testing.expect(boun.okAfter(&text, 1));
}
}
test "okMatc needs both sides" {
try std.testing.expect(boun.okMatc(.fwds, "see /a/old now", 4, 6));
try std.testing.expect(!boun.okMatc(.fwds, "see x/a/old now", 5, 6));
try std.testing.expect(!boun.okMatc(.fwds, "see /a/old2 now", 4, 6));
try std.testing.expect(boun.okMatc(.fwds, "/a/old", 0, 6));
}
test "utf16: the unit before and after decide, by its low byte" {
const pat = "/\x00a\x00";
const ok = "x\x00 \x00" ++ pat ++ " \x00y\x00";
try std.testing.expect(boun.okMatc(.u16l, ok, 4, pat.len));
const bad_before = "x\x00" ++ pat;
try std.testing.expect(!boun.okMatc(.u16l, bad_before, 2, pat.len));
const bad_after = pat ++ "z\x00";
try std.testing.expect(!boun.okMatc(.u16l, bad_after, 0, pat.len));
try std.testing.expect(boun.okMatc(.u16l, pat, 0, pat.len));
}
test "utf16: a big unit (high byte set) is never a name char; sentence dot allowed, dot+name blocked" {
const pat = "/\x00a\x00";
try std.testing.expect(boun.okMatc(.u16l, pat ++ "\x00\x30", 0, pat.len));
try std.testing.expect(boun.okMatc(.u16l, pat ++ ".\x00 \x00", 0, pat.len));
try std.testing.expect(!boun.okMatc(.u16l, pat ++ ".\x00t\x00", 0, pat.len));
try std.testing.expect(boun.okMatc(.u16l, pat ++ "/\x00b\x00", 0, pat.len));
}
const osys = @import("ut-osys-adap.zig");
const NIX: osys.Osys = .{ .wind = false, .caze = false };
const WIN: osys.Osys = .{ .wind = true, .caze = true };
const TAIL = [_][]const u8{ "zz", "qq-apps", "qq-syst" };
fn deep(osy: osys.Osys, text: []const u8, name: []const u8, tail: []const []const u8) ?u8 { return boun.tailDeep(osy, text, std.mem.lastIndexOf(u8, text, name).?, tail, 0, &.{}); }
test "tail: a bare name has depth 0; each old parent folder written before it adds one" {
try std.testing.expectEqual(@as(?u8, 0), deep(NIX, "see qq-demo-tool here", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 1), deep(NIX, "(qq-syst/qq-demo-tool)", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 2), deep(NIX, "qq-apps/qq-syst/qq-demo-tool/CLAUDE.md", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 3), deep(WIN, "x zz\\\\qq-apps\\\\qq-syst\\\\qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 3), deep(NIX, "~/zz/qq-apps/qq-syst/qq-demo-tool", "qq-demo-tool", &TAIL));
}
test "tail: another parent folder means another path (null); ., .., ~, $VAR, %VAR%, <x> and drives stop the walk" {
try std.testing.expectEqual(@as(?u8, null), deep(NIX, "foo/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, null), deep(NIX, "xqq-syst/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, null), deep(NIX, "https://github.com/u/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, null), deep(NIX, "zz-dele-auto/qq-apps/qq-syst/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 0), deep(NIX, "../qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 1), deep(NIX, "./qq-syst/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 0), deep(NIX, "$HOME/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 0), deep(WIN, "%USERPROFILE%\\qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 0), deep(NIX, "<app>/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, 0), deep(WIN, "E:/qq-demo-tool", "qq-demo-tool", &TAIL));
}
test "tail: folders with spaces match whole, and case follows the OS" {
try std.testing.expectEqual(@as(?u8, 3), deep(WIN, "C:/Users/Dell 7750/x/old", "old", &.{ "Users", "Dell 7750", "x" }));
try std.testing.expectEqual(@as(?u8, 1), deep(WIN, "QQ-SYST/qq-demo-tool", "qq-demo-tool", &TAIL));
try std.testing.expectEqual(@as(?u8, null), deep(NIX, "QQ-SYST/qq-demo-tool", "qq-demo-tool", &TAIL));
}
test "tail: once every repo folder matches, any prefix may follow (mirror roots, copies); fewer is still another path" {
const text = "data zz-tena/qq-apps/qq-syst/qq-demo-tool/jour";
const offz = std.mem.indexOf(u8, text, "qq-demo-tool").?;
try std.testing.expectEqual(@as(?u8, 2), boun.tailDeep(NIX, text, offz, &TAIL, 2, &.{}));
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, text, offz, &TAIL, 0, &.{}));
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, text, offz, &TAIL, 3, &.{}));
const half = "zz-tena/qq-syst/qq-demo-tool";
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, half, std.mem.indexOf(u8, half, "qq-demo-tool").?, &TAIL, 2, &.{}));
}
test "tail: a <placeholder> folder ends the walk like <root> does; a real other folder is still another path" {
const holo = "<partner folder>/qq-syst/qq-demo-tool/data";
try std.testing.expectEqual(@as(?u8, 1), boun.tailDeep(NIX, holo, std.mem.indexOf(u8, holo, "qq-demo-tool").?, &TAIL, 2, &.{}));
const real = "folder/qq-syst/qq-demo-tool/data";
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, real, std.mem.indexOf(u8, real, "qq-demo-tool").?, &TAIL, 2, &.{}));
}
test "tail: right after an exe folder (bin, dist target) a folder's name is its exe; deeper or other folders are not" {
const EXED = [_][]const u8{ "bin", "linux-x86_64" };
const runz = "run ~/zz/qq-apps/qq-syst/qq-demo-tool/zig-out/bin/qq-demo-tool --help";
try std.testing.expectEqual(@as(?u8, 0), boun.tailDeep(NIX, runz, std.mem.lastIndexOf(u8, runz, "qq-demo-tool").?, &TAIL, 0, &EXED));
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, runz, std.mem.lastIndexOf(u8, runz, "qq-demo-tool").?, &TAIL, 0, &.{}));
const dist = "dist/linux-x86_64/qq-demo-tool";
try std.testing.expectEqual(@as(?u8, 0), boun.tailDeep(NIX, dist, std.mem.lastIndexOf(u8, dist, "qq-demo-tool").?, &TAIL, 0, &EXED));
const othr = "usr/sbin/qq-demo-tool";
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, othr, std.mem.lastIndexOf(u8, othr, "qq-demo-tool").?, &TAIL, 0, &EXED));
const deep2 = "bin/qq-syst/qq-demo-tool";
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, deep2, std.mem.lastIndexOf(u8, deep2, "qq-demo-tool").?, &TAIL, 0, &EXED));
}
test "tail: right after a link folder (several parts, any separator) a name is old; a longer last part, a part missing or no list is another path" {
const LINK = [_][]const u8{".claude/skills"};
const cases = [_]struct { text: []const u8, want: ?u8 }{
.{ .text = "per ~/.claude/skills/qq-demo-tool/references/x.txt", .want = 0 },
.{ .text = "C:\\\\Users\\\\u\\\\.claude\\\\skills\\\\qq-demo-tool", .want = 0 },
.{ .text = "C:\\Users\\u\\.claude\\skills\\qq-demo-tool", .want = 0 },
.{ .text = ".claude/skills/qq-demo-tool", .want = 0 },
.{ .text = "my.claude/skills/qq-demo-tool", .want = null },
.{ .text = "~/skills/qq-demo-tool", .want = null },
.{ .text = "~/.claude/myskills/qq-demo-tool", .want = null },
};
for (cases) |item| try std.testing.expectEqual(item.want, boun.tailDeep(WIN, item.text, std.mem.lastIndexOf(u8, item.text, "qq-demo-tool").?, &TAIL, 0, &LINK));
const plain = "~/.claude/skills/qq-demo-tool";
try std.testing.expectEqual(@as(?u8, null), boun.tailDeep(NIX, plain, std.mem.lastIndexOf(u8, plain, "qq-demo-tool").?, &TAIL, 0, &.{}));
}
test "before: a bare name may follow a separator but never a name char or a dot" {
try std.testing.expect(boun.okBefore(.name, "a/old", 2));
try std.testing.expect(boun.okBefore(.stem, "a\\old", 2));
try std.testing.expect(!boun.okBefore(.name, "x-old", 2));
try std.testing.expect(!boun.okBefore(.name, ".old", 1));
}
test "tail: an ellipsis before a partial path means folders left out" { const tail = &.{ "as-apps", "dc-docs" }; for ([_][]const u8{ ".../dc-docs/old-app/data", "\u{2026}/dc-docs/old-app" }) |text| { const offz = std.mem.indexOf(u8, text, "old-app").?; try std.testing.expect(boun.tailDeep(.{ .wind = false, .caze = false }, text, offz, tail, 2, &.{}) != null); } try std.testing.expect(boun.tailDeep(.{ .wind = false, .caze = false }, "x/dc-docs/old-app", 10, tail, 2, &.{}) == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
