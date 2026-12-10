// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Small code highlighter for fenced code blocks
// Flo: pick comment style + keyword list by language > scan code once > escaped text with <span class="tok-?"> around each token
// I/O: arena, output list, language word, code text > escaped, highlighted HTML appended to the list
// ===================================================================
pub const std = @import("std");
pub const KW_C = [_][]const u8{ "const", "var", "let", "fn", "function", "return", "if", "else", "for", "while", "switch", "case", "break", "continue", "pub", "struct", "enum", "union", "try", "catch", "defer", "import", "export", "from", "class", "new", "this", "true", "false", "null", "undefined", "void", "int", "char", "float", "double", "bool", "static", "async", "await", "type", "interface", "package", "func", "go", "def", "elif", "in", "not", "and", "or", "None", "True", "False", "self", "lambda", "with", "as", "use", "mut", "impl", "match", "do", "then", "fi", "done", "esac", "echo", "local", "unsigned", "long", "short", "public", "private", "protected", "extends", "implements", "throw", "throws", "finally", "yield", "inline", "comptime", "errdefer", "orelse", "undefined" };
pub const Style = struct { line: []const u8, block_open: []const u8, block_close: []const u8 };
pub fn styleOf(lang: []const u8) ?Style {
const hash = [_][]const u8{ "python", "py", "bash", "sh", "shell", "zsh", "yaml", "yml", "toml", "ruby", "rb", "perl", "r", "powershell", "ps1", "dockerfile", "make", "makefile", "ini", "conf" };
const slash = [_][]const u8{ "zig", "c", "h", "cpp", "c++", "cc", "js", "javascript", "mjs", "ts", "typescript", "tsx", "jsx", "java", "go", "rust", "rs", "cs", "csharp", "swift", "kotlin", "kt", "php", "css", "scss", "json", "jsonc", "dart", "scala" };
const dash = [_][]const u8{ "sql", "lua", "haskell", "hs" };
for (hash) |h| if (std.ascii.eqlIgnoreCase(h, lang)) return .{ .line = "#", .block_open = "", .block_close = "" };
for (slash) |h| if (std.ascii.eqlIgnoreCase(h, lang)) return .{ .line = if (std.mem.eql(u8, lang, "css")) "" else "//", .block_open = "/*", .block_close = "*/" };
for (dash) |h| if (std.ascii.eqlIgnoreCase(h, lang)) return .{ .line = "--", .block_open = "/*", .block_close = "*/" };
return null;
}
pub fn esc(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), s: []const u8) !void {
for (s) |c| switch (c) {
'&' => try out.appendSlice(a, "&amp;"),
'<' => try out.appendSlice(a, "&lt;"),
'>' => try out.appendSlice(a, "&gt;"),
'"' => try out.appendSlice(a, "&quot;"),
'{' => try out.appendSlice(a, "&#123;"),
'}' => try out.appendSlice(a, "&#125;"),
else => try out.append(a, c),
};
}
pub fn span(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), cls: []const u8, s: []const u8) !void {
try out.appendSlice(a, "<span class=\"tok-");
try out.appendSlice(a, cls);
try out.appendSlice(a, "\">");
try esc(a, out, s);
try out.appendSlice(a, "</span>");
}
pub fn isKw(w: []const u8) bool {
for (KW_C) |k| if (std.mem.eql(u8, k, w)) return true;
return false;
}
pub fn highlight(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), lang: []const u8, code: []const u8) !bool {
const st = styleOf(lang) orelse return false;
var i: usize = 0;
while (i < code.len) {
const c = code[i];
if (st.line.len > 0 and std.mem.startsWith(u8, code[i..], st.line)) {
const e = std.mem.indexOfScalarPos(u8, code, i, '\n') orelse code.len;
try span(a, out, "c", code[i..e]);
i = e;
} else if (st.block_open.len > 0 and std.mem.startsWith(u8, code[i..], st.block_open)) {
const e = if (std.mem.indexOfPos(u8, code, i + 2, st.block_close)) |k| k + st.block_close.len else code.len;
try span(a, out, "c", code[i..e]);
i = e;
} else if (c == '"' or c == '\'' or c == '`') {
var j = i + 1;
while (j < code.len and code[j] != c and code[j] != '\n') : (j += 1) {
if (code[j] == '\\') j += 1;
}
const e = @min(j + 1, code.len);
try span(a, out, "s", code[i..e]);
i = e;
} else if (std.ascii.isDigit(c) and (i == 0 or !(std.ascii.isAlphanumeric(code[i - 1]) or code[i - 1] == '_'))) {
var j = i;
while (j < code.len and (std.ascii.isAlphanumeric(code[j]) or code[j] == '.' or code[j] == '_')) j += 1;
try span(a, out, "n", code[i..j]);
i = j;
} else if (std.ascii.isAlphabetic(c) or c == '_' or c == '@') {
var j = i + 1;
while (j < code.len and (std.ascii.isAlphanumeric(code[j]) or code[j] == '_')) j += 1;
if (isKw(code[i..j])) try span(a, out, "k", code[i..j]) else try esc(a, out, code[i..j]);
i = j;
} else {
try esc(a, out, code[i .. i + 1]);
i += 1;
}
}
return true;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
