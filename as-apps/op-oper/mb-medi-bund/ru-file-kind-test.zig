// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the file-type sniff: images (JPEG XL from Zalo too), video, audio, docs, web pages refused, unknown binary kept
// Flo: first bytes + Content-Type > sniff > ext + MIME or refusal
// I/O: pure
// Run: zig build test -Dfile=ru-file-kind-test.zig
// ===================================================================
const std = @import("std"); const fk = @import("ru-file-kind.zig");
const tt = std.testing;
fn ext(head: []const u8, ctyp: []const u8) []const u8 { return switch (fk.sniff(head, ctyp)) { .okay => |knd| knd.extz, .html => "HTML", .empt => "EMPTY" }; }
test "images by magic, never by the link or the header" { try tt.expectEqualStrings("jpg", ext("\xFF\xD8\xFF\xE0rest", "text/plain")); try tt.expectEqualStrings("png", ext("\x89PNG\r\n\x1A\nrest", "")); try tt.expectEqualStrings("gif", ext("GIF89a", "")); try tt.expectEqualStrings("webp", ext("RIFF\x00\x00\x00\x00WEBPVP8 ", "")); try tt.expectEqualStrings("jxl", ext("\xFF\x0A\xFA\x7F", "")); try tt.expectEqualStrings("jxl", ext("\x00\x00\x00\x0CJXL \x0D\x0A\x87\x0Amore", "")); try tt.expectEqualStrings("heic", ext("\x00\x00\x00\x18ftypheic", "")); try tt.expectEqualStrings("avif", ext("\x00\x00\x00\x18ftypavif", "")); }
test "video, audio, documents" { try tt.expectEqualStrings("mp4", ext("\x00\x00\x00\x20ftypisom", "")); try tt.expectEqualStrings("mov", ext("\x00\x00\x00\x14ftypqt  ", "")); try tt.expectEqualStrings("webm", ext("\x1A\x45\xDF\xA3", "")); try tt.expectEqualStrings("mp3", ext("ID3\x04", "")); try tt.expectEqualStrings("amr", ext("#!AMR\n", "")); try tt.expectEqualStrings("pdf", ext("%PDF-1.7", "")); try tt.expectEqualStrings("zip", ext("PK\x03\x04", "")); try tt.expectEqualStrings("wav", ext("RIFF\x00\x00\x00\x00WAVEfmt ", "")); }
test "a web page, a text or JSON error, an empty body are refused; unknown binary is kept as bin" { try tt.expectEqualStrings("HTML", ext("<!DOCTYPE html><html>", "")); try tt.expectEqualStrings("HTML", ext("\xEF\xBB\xBF  \n<html>", "")); try tt.expectEqualStrings("HTML", ext("please log in", "text/html; charset=utf-8")); try tt.expectEqualStrings("HTML", ext("{\"error\":1}", "application/json")); try tt.expectEqualStrings("EMPTY", ext("", "image/jpeg")); try tt.expectEqualStrings("bin", ext("\x01\x02\x03", "application/octet-stream")); try tt.expectEqualStrings("jpg", ext("\xFF\xD8\xFF", "text/html")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
