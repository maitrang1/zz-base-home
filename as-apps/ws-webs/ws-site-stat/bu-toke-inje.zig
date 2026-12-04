// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The token engine for partials, strings, vars, components
// Flo: scan "{{" > find "}}" > partial (recurse, depth cap) | i18n (escaped) | c: (block body to {{/c}} first) | var (escaped unless raw) > else error
// I/O: arena, text, its file name, vars, Hooks (partials, strings, components) > text with every token replaced, or error + Err{ file, line, msg, token }
// ===================================================================
pub const std = @import("std");
pub const he = @import("ec-html-esca.zig");
pub const CF = .{ .max_depth = @as(usize, 8), .max_token = @as(usize, 2048) };
pub const Var = struct { k: []const u8, v: []const u8, raw: bool = false };
pub const Arg = struct { k: []const u8, v: []const u8 };
pub const Src = struct { text: []const u8, file: []const u8 };
pub const Err = struct { file: []const u8 = "", line: usize = 0, msg: []const u8 = "", token: []const u8 = "" };
pub const TokErro = error{Token};
pub const Hooks = struct {
ctx: *anyopaque,
partial: *const fn (ctx: *anyopaque, name: []const u8) anyerror!?Src,
string: *const fn (ctx: *anyopaque, key: []const u8) ?[]const u8,
comp: *const fn (ctx: *anyopaque, name: []const u8, args: []const Arg, body: ?[]const u8, err: *Err) anyerror![]const u8,
has_body: *const fn (name: []const u8) bool,
};
pub const Job = struct {
a: std.mem.Allocator,
vars: []const Var,
hooks: Hooks,
err: *Err,
src_text: []const u8 = "",
lenient: bool = false,
};
pub fn lineOf(text: []const u8, pos: usize) usize {
return std.mem.count(u8, text[0..@min(pos, text.len)], "\n") + 1;
}
pub fn fail(j: Job, text: []const u8, file: []const u8, pos: usize, token: []const u8, msg: []const u8) TokErro {
var line = lineOf(text, pos);
if (j.src_text.len > 0 and token.len > 0) {
if (std.mem.indexOf(u8, j.src_text, token)) |p| line = lineOf(j.src_text, p);
}
j.err.* = .{ .file = file, .line = line, .msg = msg, .token = token };
return TokErro.Token;
}
pub fn lookup(vars: []const Var, k: []const u8) ?Var {
var i = vars.len;
while (i > 0) {
i -= 1;
if (std.mem.eql(u8, vars[i].k, k)) return vars[i];
}
return null;
}
pub fn parseArgs(a: std.mem.Allocator, s: []const u8) !struct { name: []const u8, args: []const Arg } {
var i: usize = 0;
while (i < s.len and s[i] != ' ' and s[i] != '\t') i += 1;
const name = s[0..i];
var args: std.ArrayListUnmanaged(Arg) = .empty;
while (i < s.len) {
while (i < s.len and (s[i] == ' ' or s[i] == '\t')) i += 1;
if (i >= s.len) break;
const ks = i;
while (i < s.len and s[i] != '=' and s[i] != ' ') i += 1;
const k = s[ks..i];
if (i >= s.len or s[i] != '=') return error.BadArgs;
i += 1;
var v: []const u8 = "";
if (i < s.len and (s[i] == '"' or s[i] == '\'')) {
const q = s[i];
const e = std.mem.indexOfScalarPos(u8, s, i + 1, q) orelse return error.BadArgs;
v = s[i + 1 .. e];
i = e + 1;
} else {
const vs = i;
while (i < s.len and s[i] != ' ' and s[i] != '\t') i += 1;
v = s[vs..i];
}
if (k.len == 0) return error.BadArgs;
try args.append(a, .{ .k = k, .v = v });
}
return .{ .name = name, .args = try args.toOwnedSlice(a) };
}
pub fn closeOf(text: []const u8, from: usize, hooks: Hooks) ?usize {
var depth: usize = 1;
var i = from;
while (std.mem.indexOfPos(u8, text, i, "{{")) |p| {
const e = std.mem.indexOfPos(u8, text, p + 2, "}}") orelse return null;
const body = text[p + 2 .. e];
if (std.mem.eql(u8, body, "/c")) {
depth -= 1;
if (depth == 0) return p;
} else if (std.mem.startsWith(u8, body, "c:")) {
const sp = std.mem.indexOfAny(u8, body, " \t") orelse body.len;
if (hooks.has_body(body[2..sp])) depth += 1;
}
i = e + 2;
}
return null;
}
pub fn inject(j: Job, text: []const u8, file: []const u8, depth: usize) anyerror![]const u8 {
if (std.mem.indexOf(u8, text, "{{") == null) return text;
if (depth > CF.max_depth) return fail(j, text, file, 0, "", "partials or components nest more than 8 deep");
const a = j.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
while (std.mem.indexOfPos(u8, text, i, "{{")) |p| {
try out.appendSlice(a, text[i..p]);
const e = std.mem.indexOfPos(u8, text, p + 2, "}}") orelse return fail(j, text, file, p, text[p..@min(p + 40, text.len)], "token never closed with }}");
const tok = text[p .. e + 2];
if (tok.len > CF.max_token or std.mem.indexOfScalar(u8, tok, '\n') != null) return fail(j, text, file, p, text[p..@min(p + 40, text.len)], "token never closed with }} on the same line");
const body = std.mem.trim(u8, text[p + 2 .. e], " ");
i = e + 2;
if (j.lenient and !std.mem.startsWith(u8, body, "arg.") and !std.mem.eql(u8, body, "c.body")) {
try out.appendSlice(a, tok);
continue;
}
if (std.mem.startsWith(u8, body, "partial:")) {
const src = (try j.hooks.partial(j.hooks.ctx, body[8..])) orelse return fail(j, text, file, p, tok, "unknown partial");
try out.appendSlice(a, try inject(j, src.text, src.file, depth + 1));
} else if (std.mem.startsWith(u8, body, "i18n:")) {
const v = j.hooks.string(j.hooks.ctx, body[5..]) orelse return fail(j, text, file, p, tok, "missing string (add it to source/i18n)");
try he.put(a, &out, v);
} else if (std.mem.startsWith(u8, body, "c:")) {
const pa = parseArgs(a, body[2..]) catch return fail(j, text, file, p, tok, "bad component arguments (use name=\"value\")");
var inner: ?[]const u8 = null;
if (j.hooks.has_body(pa.name)) {
const c = closeOf(text, i, j.hooks) orelse return fail(j, text, file, p, tok, "component block never closed with {{/c}}");
inner = try inject(j, text[i..c], file, depth + 1);
i = c + "{{/c}}".len;
}
const html = j.hooks.comp(j.hooks.ctx, pa.name, pa.args, inner, j.err) catch |er| {
if (er == TokErro.Token) {
if (j.err.file.len == 0) j.err.file = file;
if (j.err.line == 0) j.err.line = lineOf(text, p);
if (j.err.token.len == 0) j.err.token = tok;
return er;
}
return er;
};
try out.appendSlice(a, try inject(j, html, file, depth + 1));
} else if (std.mem.eql(u8, body, "/c")) {
return fail(j, text, file, p, tok, "{{/c}} without an open block component");
} else if (lookup(j.vars, body)) |v| {
if (v.raw) try out.appendSlice(a, v.v) else try he.put(a, &out, v.v);
} else return fail(j, text, file, p, tok, "unknown token");
}
try out.appendSlice(a, text[i..]);
return out.toOwnedSlice(a);
}
pub fn check(text: []const u8) ?struct { line: usize, token: []const u8 } {
var i: usize = 0;
while (std.mem.indexOfPos(u8, text, i, "{{")) |p| {
const e = std.mem.indexOfPos(u8, text, p + 2, "}}") orelse return .{ .line = lineOf(text, p), .token = text[p..@min(p + 40, text.len)] };
const body = std.mem.trim(u8, text[p + 2 .. e], " ");
const ok = std.mem.startsWith(u8, body, "partial:") or std.mem.startsWith(u8, body, "i18n:") or std.mem.startsWith(u8, body, "c:") or std.mem.eql(u8, body, "/c") or std.mem.startsWith(u8, body, "site.") or std.mem.startsWith(u8, body, "page.") or std.mem.startsWith(u8, body, "asset.");
if (!ok) return .{ .line = lineOf(text, p), .token = text[p .. e + 2] };
i = e + 2;
}
return null;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
