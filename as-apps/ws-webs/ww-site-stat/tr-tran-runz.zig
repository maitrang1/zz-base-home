// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The translate command: fill missing strings, posts, pages
// Flo: sites > per language: plan (missing, or source changed while the copy is untouched) > dry-run ? list : per item ask provider (then fallback) > parity check > atomic write > state hash saved
// I/O: --site <id>|all --lang x --only strings|posts|pages --slug x --live > stdout plan or results + summary; exit 0 | 2 no provider | 4 missing key | 5 partial | 1 failed
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const out = @import("io-outp-text.zig");
pub const cl = @import("cf-conf-load.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const kd = @import("st-kitz-data.zig");
pub const il = @import("lc-lang-load.zig");
pub const hc = @import("nt-http-call.zig");
pub const tp = @import("tr-tran-pari.zig");
pub const cb = @import("cm-comm-buil.zig");
pub const ds = @import("db-site-stor.zig");
pub const CF = .{ .max = @as(usize, 8 << 20), .batch = @as(usize, 60), .begin = "BEGIN-DOCUMENT", .end = "END-DOCUMENT" };
pub const Kind = enum { strings, posts, pages };
pub const StateRow = struct { src: []const u8, out: []const u8 };
pub const State = std.json.ArrayHashMap(StateRow);
pub const Item = struct { kind: Kind, lang: []const u8, slug: []const u8 = "", src_path: []const u8 = "", out_path: []const u8 = "", keys: []const []const u8 = &.{}, why: []const u8 };
pub const Run = struct {
c: *const ctxm.Ctx,
a: std.mem.Allocator,
site: sc.Site,
id: []const u8,
src_dir: []const u8,
info: []const il.LangInfo,
state: State = .{},
done: usize = 0,
failed: usize = 0,
needs_key: bool = false,
keep_cache: std.StringHashMapUnmanaged([]const []const u8) = .empty,
keep_err: []const u8 = "",
pub fn fail(r: *Run, label: []const u8, why: []const u8) void {
r.failed += 1;
out.err(r.c.io, "{s}: {s}: skipped, nothing written ({s})", .{ r.id, label, why });
}
};
pub fn sha(a: std.mem.Allocator, s: []const u8) []const u8 {
const h = fa.sha256Hex(s);
return a.dupe(u8, h[0..32]) catch "";
}
pub fn langName(r: *Run, code: []const u8) []const u8 {
for (r.info) |l| if (std.mem.eql(u8, l.code, code)) return std.fmt.allocPrint(r.a, "{s} ({s})", .{ l.name, code }) catch code;
return code;
}
pub fn chain(r: *Run, kind: Kind) []const []const u8 {
const t = r.site.translate;
const first = switch (kind) {
.strings => if (t.per_type.strings.len > 0) t.per_type.strings else t.provider,
.posts => if (t.per_type.posts.len > 0) t.per_type.posts else t.provider,
.pages => if (t.per_type.pages.len > 0) t.per_type.pages else t.provider,
};
var list: std.ArrayListUnmanaged([]const u8) = .empty;
if (first.len > 0) list.append(r.a, first) catch {};
if (t.fallback.len > 0 and !std.mem.eql(u8, t.fallback, first)) list.append(r.a, t.fallback) catch {};
return list.items;
}
pub fn clean(s_in: []const u8) []const u8 {
var s = std.mem.trim(u8, s_in, " \t\r\n");
if (std.mem.startsWith(u8, s, "```")) {
const nl = std.mem.indexOfScalar(u8, s, '\n') orelse return "";
s = s[nl + 1 ..];
if (std.mem.lastIndexOf(u8, s, "```")) |e| s = s[0..e];
}
s = std.mem.trim(u8, s, " \t\r\n");
if (std.mem.startsWith(u8, s, CF.begin)) s = std.mem.trim(u8, s[CF.begin.len..], " \t\r\n");
if (std.mem.endsWith(u8, s, CF.end)) s = std.mem.trim(u8, s[0 .. s.len - CF.end.len], " \t\r\n");
return s;
}
pub const Msg = struct { role: []const u8, content: []const u8 };
pub const ChatReq = struct { model: []const u8, temperature: f32 = 0, messages: []const Msg };
pub const Answer = struct { text: []const u8 = "", why: []const u8 = "" };
pub fn ask(r: *Run, p: cl.Provider, kind: Kind, system: []const u8, doc: []const u8, src_lang: []const u8, lang: []const u8) Answer {
const a = r.a;
var hdrs: std.ArrayListUnmanaged(std.http.Header) = .empty;
hdrs.append(a, .{ .name = "content-type", .value = "application/json" }) catch return .{ .why = "out of memory" };
if (p.key_env.len > 0) {
const key = r.c.envGet(p.key_env) orelse {
r.needs_key = true;
return .{ .why = std.fmt.allocPrint(a, "env var {s} (the key of provider {s}) is not set", .{ p.key_env, p.name }) catch "key missing" };
};
hdrs.append(a, .{ .name = "authorization", .value = std.mem.concat(a, u8, &.{ "Bearer ", key }) catch return .{ .why = "out of memory" } }) catch {};
}
var url: []const u8 = p.base_url;
var body: []const u8 = "";
if (std.mem.eql(u8, p.kind, "nllb")) {
if (kind != .strings) return .{ .why = "an nllb provider translates plain strings only" };
body = std.json.Stringify.valueAlloc(a, .{ .text = doc, .source = src_lang, .target = lang }, .{}) catch return .{ .why = "out of memory" };
} else {
url = std.mem.concat(a, u8, &.{ std.mem.trimEnd(u8, p.base_url, "/"), "/chat/completions" }) catch return .{ .why = "out of memory" };
const model = if (r.site.translate.model.len > 0) r.site.translate.model else p.model;
const user = std.mem.concat(a, u8, &.{ CF.begin, "\n", doc, "\n", CF.end }) catch return .{ .why = "out of memory" };
const msgs = [_]Msg{ .{ .role = "system", .content = system }, .{ .role = "user", .content = user } };
body = std.json.Stringify.valueAlloc(a, ChatReq{ .model = model, .messages = &msgs }, .{}) catch return .{ .why = "out of memory" };
}
const resp = hc.call(r.c.io, a, .{ .method = .POST, .url = url, .headers = hdrs.items, .body = body, .timeout_s = p.timeout_s }) catch |e| return .{ .why = std.fmt.allocPrint(a, "{s}: {s}", .{ p.name, @errorName(e) }) catch "call failed" };
if (resp.status != 200) return .{ .why = std.fmt.allocPrint(a, "{s}: HTTP {d}", .{ p.name, resp.status }) catch "bad status" };
const v = std.json.parseFromSliceLeaky(std.json.Value, a, resp.body, .{ .allocate = .alloc_always }) catch return .{ .why = "the answer is not JSON" };
if (std.mem.eql(u8, p.kind, "nllb")) {
if (v == .object) {
if (v.object.get("text")) |t| if (t == .string) return .{ .text = t.string };
if (v.object.get("translation")) |t| if (t == .string) return .{ .text = t.string };
}
return .{ .why = "nllb answer has no text" };
}
if (v != .object) return .{ .why = "unexpected answer" };
const choices = v.object.get("choices") orelse return .{ .why = "answer has no choices" };
if (choices != .array or choices.array.items.len == 0) return .{ .why = "answer has no choices" };
const msg = choices.array.items[0];
if (msg != .object) return .{ .why = "unexpected answer" };
const m = msg.object.get("message") orelse return .{ .why = "answer has no message" };
if (m != .object) return .{ .why = "unexpected answer" };
const content = m.object.get("content") orelse return .{ .why = "answer has no content" };
if (content != .string) return .{ .why = "answer content is not text" };
return .{ .text = clean(content.string) };
}
pub fn prompt(r: *Run, name: []const u8, lang: []const u8, extra: []const []const u8) ![]const u8 {
const t = (try kd.get(r.c.io, r.a, r.c.cfg.kit_dir, name)) orelse return error.NoPrompt;
const x = try std.mem.replaceOwned(u8, r.a, t, "{src}", langName(r, r.site.langs.default));
const kw = try std.mem.concat(r.a, []const u8, &.{ r.site.translate.keep, extra });
const y = try std.mem.replaceOwned(u8, r.a, x, "{keep}", try std.mem.join(r.a, ", ", kw));
return std.mem.replaceOwned(u8, r.a, y, "{lang}", langName(r, lang));
}
pub fn isKept(r: *Run, v: []const u8, words: []const []const u8) bool {
const t = std.mem.trim(u8, v, " \t\r\n");
for (r.site.translate.keep) |w| if (std.ascii.eqlIgnoreCase(t, w)) return true;
for (words) |w| if (std.ascii.eqlIgnoreCase(t, w)) return true;
return false;
}
pub fn keepWords(r: *Run, lang: []const u8) ![]const []const u8 {
if (r.keep_cache.get(lang)) |w| return w;
const a = r.a;
var all: std.ArrayListUnmanaged([]const u8) = .empty;
const dir_path = std.fs.path.dirname(r.src_dir) orelse r.src_dir;
const suffix = try std.fmt.allocPrint(a, "-keep-en-{s}.json", .{lang});
var dir_opt = std.Io.Dir.cwd().openDir(r.c.io, dir_path, .{ .iterate = true }) catch null;
if (dir_opt) |*dir| {
defer dir.close(r.c.io);
var it = dir.iterate();
while (try it.next(r.c.io)) |e| {
if (e.kind != .file or !std.mem.endsWith(u8, e.name, suffix)) continue;
const text = (try fa.readOpt(r.c.io, a, try fa.under(a, dir_path, e.name), CF.max)) orelse continue;
const t = if (std.mem.startsWith(u8, text, "\xEF\xBB\xBF")) text[3..] else text;
const list = std.json.parseFromSliceLeaky([]const []const u8, a, t, .{ .allocate = .alloc_always }) catch {
r.keep_err = try std.fmt.allocPrint(a, "{s} must be a JSON list of words, like [\"blog\",\"email\"]", .{e.name});
return error.BadKeep;
};
try all.appendSlice(a, list);
}
}
try r.keep_cache.put(a, lang, all.items);
return all.items;
}
pub fn countWord(hay: []const u8, w: []const u8) usize {
if (w.len == 0 or hay.len < w.len) return 0;
var n: usize = 0;
var i: usize = 0;
while (i + w.len <= hay.len) : (i += 1) {
if (!std.ascii.eqlIgnoreCase(hay[i .. i + w.len], w)) continue;
if (i > 0 and std.ascii.isAlphanumeric(hay[i - 1])) continue;
const e = i + w.len;
if (e < hay.len and std.ascii.isAlphanumeric(hay[e])) continue;
n += 1;
i += w.len - 1;
}
return n;
}
pub fn inText(a: std.mem.Allocator, words: []const []const u8, text: []const u8) ![]const []const u8 {
var out_l: std.ArrayListUnmanaged([]const u8) = .empty;
for (words) |w| if (countWord(text, w) > 0) try out_l.append(a, w);
return out_l.items;
}
pub fn lostWord(words: []const []const u8, src: []const u8, ans: []const u8) ?[]const u8 {
for (words) |w| {
const n = countWord(src, w);
if (n > 0 and countWord(ans, w) < n) return w;
}
return null;
}
pub fn flatStrings(a: std.mem.Allocator, text: []const u8) !il.Strings {
return il.parseStrings(a, text);
}
pub fn sortedKeys(a: std.mem.Allocator, m: il.Strings) ![]const []const u8 {
var keys: std.ArrayListUnmanaged([]const u8) = .empty;
var it = m.iterator();
while (it.next()) |e| try keys.append(a, e.key_ptr.*);
std.mem.sort([]const u8, keys.items, {}, struct {
fn lt(_: void, x: []const u8, y: []const u8) bool {
return std.mem.lessThan(u8, x, y);
}
}.lt);
return keys.items;
}
pub fn nested(a: std.mem.Allocator, m: il.Strings) ![]const u8 {
var root: std.json.ObjectMap = .empty;
for (try sortedKeys(a, m)) |k| {
var cur = &root;
var it = std.mem.splitScalar(u8, k, '.');
var parts: std.ArrayListUnmanaged([]const u8) = .empty;
while (it.next()) |p| try parts.append(a, p);
var flat = false;
for (parts.items[0 .. parts.items.len - 1]) |p| {
const gop = try cur.getOrPut(a, p);
if (!gop.found_existing) gop.value_ptr.* = .{ .object = .empty };
if (gop.value_ptr.* != .object) {
flat = true;
break;
}
cur = &gop.value_ptr.object;
}
if (flat) {
try root.put(a, k, .{ .string = m.get(k).? });
} else try cur.put(a, parts.items[parts.items.len - 1], .{ .string = m.get(k).? });
}
const body = try std.json.Stringify.valueAlloc(a, std.json.Value{ .object = root }, .{ .whitespace = .indent_2 });
return std.mem.concat(a, u8, &.{ body, "\n" });
}
pub fn needs(r: *Run, key: []const u8, src: []const u8, cur: ?[]const u8) ?[]const u8 {
const now = cur orelse return "missing";
const st = r.state.map.get(key) orelse return null;
if (std.mem.eql(u8, st.src, sha(r.a, src))) return null;
if (!std.mem.eql(u8, st.out, sha(r.a, now))) return null;
return "source changed";
}
pub const zplan1 = @import("tr-tran-plan.zig");
pub const plan = zplan1.plan;
pub const tryChain = zplan1.tryChain;
pub const stringsCheck = zplan1.stringsCheck;
pub const mdCheck = zplan1.mdCheck;
pub const htmlCheck = zplan1.htmlCheck;
pub const saveState = zplan1.saveState;
pub const loadState = zplan1.loadState;
pub const doItem = zplan1.doItem;
pub const run = zplan1.run;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
