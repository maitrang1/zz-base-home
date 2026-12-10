// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Plan, try, and run translation items
// Flo: sites > per language: plan (missing, or source changed while the copy is untouched) > dry-run ? list : per item ask provider (then fallback) > parity check > atomic write > state hash saved
// I/O: --site <id>|all --lang x --only strings|posts|pages --slug x --live > stdout plan or results + summary; exit 0 | 2 no provider | 4 missing key | 5 partial | 1 failed
// ===================================================================
pub const std = @import("std");
pub const ctxm = @import("ct-ctrl-ctxz.zig");
pub const out = @import("io-outp-text.zig");
pub const cl = @import("cf-conf-load.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const il = @import("lc-lang-load.zig");
pub const tp = @import("tr-tran-pari.zig");
pub const cb = @import("cm-comm-buil.zig");
pub const ds = @import("db-site-stor.zig");
const zhome = @import("tr-tran-runz.zig");
const CF = zhome.CF;
const Kind = zhome.Kind;
const Item = zhome.Item;
const Run = zhome.Run;
const sha = zhome.sha;
const chain = zhome.chain;
const Answer = zhome.Answer;
const ask = zhome.ask;
const prompt = zhome.prompt;
const isKept = zhome.isKept;
const keepWords = zhome.keepWords;
const inText = zhome.inText;
const lostWord = zhome.lostWord;
const flatStrings = zhome.flatStrings;
const sortedKeys = zhome.sortedKeys;
const nested = zhome.nested;
const needs = zhome.needs;
pub fn plan(r: *Run, lang: []const u8, only: ?Kind, slug: ?[]const u8, items: *std.ArrayListUnmanaged(Item)) !void {
const a = r.a;
const c = r.c;
if (only == null or only.? == .strings) if (slug == null) {
const sp = try il.stringsPath(a, r.src_dir, r.site.langs.default, r.site.langs.default);
if (try fa.readOpt(c.io, a, sp, CF.max)) |st| {
const srcm = try flatStrings(a, st);
const op = try il.stringsPath(a, r.src_dir, r.site.langs.default, lang);
const tgt: il.Strings = if (try fa.readOpt(c.io, a, op, CF.max)) |t| try flatStrings(a, t) else .empty;
var keys: std.ArrayListUnmanaged([]const u8) = .empty;
for (try sortedKeys(a, srcm)) |k| {
if (il.locked(r.site.translate.en_keys, k)) continue;
const sk = try std.mem.concat(a, u8, &.{ "str:", lang, ":", k });
if (needs(r, sk, srcm.get(k).?, tgt.get(k)) != null) try keys.append(a, k);
}
if (keys.items.len > 0) try items.append(a, .{ .kind = .strings, .lang = lang, .src_path = sp, .out_path = op, .keys = keys.items, .why = try std.fmt.allocPrint(a, "{d} strings missing or changed", .{keys.items.len}) });
}
};
inline for (.{ .{ Kind.posts, "posts", "index.md" }, .{ Kind.pages, "pages", "index.html" } }) |t| {
if (only == null or only.? == t[0]) {
const root = try fa.under(a, r.src_dir, t[1]);
var dir_opt = std.Io.Dir.cwd().openDir(c.io, root, .{ .iterate = true }) catch null;
if (dir_opt) |*dir| {
defer dir.close(c.io);
var names: std.ArrayListUnmanaged([]const u8) = .empty;
var it = dir.iterate();
while (try it.next(c.io)) |e| if (e.kind == .directory) try names.append(a, try a.dupe(u8, e.name));
std.mem.sort([]const u8, names.items, {}, struct {
fn lt(_: void, x: []const u8, y: []const u8) bool {
return std.mem.lessThan(u8, x, y);
}
}.lt);
for (names.items) |s| {
if (slug) |want| if (!std.mem.eql(u8, want, s)) continue;
const sp = try fa.under(a, root, try std.mem.concat(a, u8, &.{ s, "/", t[2] }));
const src = (try fa.readOpt(c.io, a, sp, CF.max)) orelse continue;
if (t[0] == .posts and std.mem.indexOf(u8, src, "\ndraft: true") != null) continue;
const op = if (t[0] == .posts) try fa.under(a, root, try std.mem.concat(a, u8, &.{ s, "/", lang, ".md" })) else try fa.under(a, root, try std.mem.concat(a, u8, &.{ s, "/", lang, "/index.html" }));
const cur = try fa.readOpt(c.io, a, op, CF.max);
const key = try std.mem.concat(a, u8, &.{ t[1], ":", s, ":", lang });
if (needs(r, key, src, cur)) |why| try items.append(a, .{ .kind = t[0], .lang = lang, .slug = s, .src_path = sp, .out_path = op, .why = why }) else if (cur != null and r.state.map.get(key) != null and !std.mem.eql(u8, r.state.map.get(key).?.out, sha(r.a, cur.?))) out.note(c.io, "note: {s}/{s}/{s} was edited by hand: kept as it is", .{ r.id, t[1], s });
}
}
}
}
}
pub fn tryChain(r: *Run, kind: Kind, system: []const u8, doc: []const u8, lang: []const u8, check: *const fn (std.mem.Allocator, []const u8, []const u8) anyerror!?[]const u8, words: []const []const u8) Answer {
var last: []const u8 = "no provider";
for (chain(r, kind)) |name| {
const p = cl.provider(r.c.cfg, name) orelse {
last = std.fmt.allocPrint(r.a, "provider {s} is not in translate_providers", .{name}) catch "unknown provider";
continue;
};
const ans = ask(r, p, kind, system, doc, r.site.langs.default, lang);
if (ans.why.len > 0) {
last = ans.why;
continue;
}
if (check(r.a, doc, ans.text) catch "check failed") |bad| {
last = std.fmt.allocPrint(r.a, "{s} rejected: {s}", .{ name, bad }) catch "rejected";
continue;
}
if (lostWord(words, doc, ans.text)) |w| {
last = std.fmt.allocPrint(r.a, "{s} rejected: the English word \"{s}\" was translated", .{ name, w }) catch "rejected";
continue;
}
return ans;
}
return .{ .why = last };
}
pub fn stringsCheck(a: std.mem.Allocator, src: []const u8, ans: []const u8) anyerror!?[]const u8 {
const sv = try std.json.parseFromSliceLeaky(std.json.Value, a, src, .{});
const av = std.json.parseFromSliceLeaky(std.json.Value, a, ans, .{ .allocate = .alloc_always }) catch return "the answer is not a JSON object";
if (av != .object or sv != .object) return "the answer is not a JSON object";
if (av.object.count() != sv.object.count()) return "keys added or missing";
var it = sv.object.iterator();
while (it.next()) |e| {
const got = av.object.get(e.key_ptr.*) orelse return "a key is missing";
if (got != .string) return "a value is not text";
if (try tp.strings(a, e.value_ptr.string, got.string)) |bad| return bad;
}
return null;
}
pub fn mdCheck(a: std.mem.Allocator, src: []const u8, ans: []const u8) anyerror!?[]const u8 {
return tp.markdown(a, src, ans);
}
pub fn htmlCheck(a: std.mem.Allocator, src: []const u8, ans: []const u8) anyerror!?[]const u8 {
return tp.html(a, src, ans);
}
pub fn saveState(r: *Run) void {
const db = ds.openSite(r.c.io, r.a, r.c.root, r.id) catch return;
defer db.close();
db.exec("BEGIN IMMEDIATE") catch return;
const st = db.prep("INSERT INTO trn_state(key, src, out, ts) VALUES(?1, ?2, ?3, ?4) ON CONFLICT(key) DO UPDATE SET src=excluded.src, out=excluded.out, ts=excluded.ts") catch {
db.exec("ROLLBACK") catch {};
return;
};
defer st.done();
var it = r.state.map.iterator();
while (it.next()) |e| {
st.reset();
st.text(1, e.key_ptr.*);
st.text(2, e.value_ptr.src);
st.text(3, e.value_ptr.out);
st.int(4, r.c.nowS());
_ = st.step() catch {
db.exec("ROLLBACK") catch {};
return;
};
}
db.exec("COMMIT") catch {};
}
pub fn loadState(r: *Run) !void {
const db = (try ds.peekSite(r.a, r.c.root, r.id)) orelse return;
defer db.close();
const st = try db.prep("SELECT key, src, out FROM trn_state");
defer st.done();
while (try st.step()) try r.state.map.put(r.a, try st.colDup(r.a, 0), .{ .src = try st.colDup(r.a, 1), .out = try st.colDup(r.a, 2) });
}
pub fn doItem(r: *Run, it: Item) void {
const a = r.a;
const c = r.c;
const label = if (it.kind == .strings) std.fmt.allocPrint(a, "strings -> {s}", .{it.lang}) catch "" else std.fmt.allocPrint(a, "{s}/{s} -> {s}", .{ @tagName(it.kind), it.slug, it.lang }) catch "";
if (it.kind == .strings) {
const srcm = flatStrings(a, fa.read(c.io, a, it.src_path, CF.max) catch return r.fail(label, "cannot read the source strings")) catch return r.fail(label, "the source strings do not parse");
var tgt: il.Strings = if (fa.readOpt(c.io, a, it.out_path, CF.max) catch null) |t| (flatStrings(a, t) catch .empty) else .empty;
const words = keepWords(r, it.lang) catch return r.fail(label, if (r.keep_err.len > 0) r.keep_err else "cannot read the keep-en list");
var joined: std.ArrayListUnmanaged(u8) = .empty;
for (it.keys) |k| {
joined.appendSlice(a, srcm.get(k).?) catch return;
joined.append(a, '\n') catch return;
}
const system = prompt(r, "prompts/translate-strings.v1.txt", it.lang, inText(a, words, joined.items) catch return) catch return r.fail(label, "kit prompt missing");
var i: usize = 0;
while (i < it.keys.len) : (i += CF.batch) {
const part = it.keys[i..@min(it.keys.len, i + CF.batch)];
var sub: std.json.ObjectMap = .empty;
for (part) |k| {
if (isKept(r, srcm.get(k).?, words)) tgt.put(a, k, srcm.get(k).?) catch return else sub.put(a, k, .{ .string = srcm.get(k).? }) catch return;
}
if (sub.count() == 0) continue;
const doc = std.json.Stringify.valueAlloc(a, std.json.Value{ .object = sub }, .{ .whitespace = .indent_1 }) catch return;
const ans = tryChain(r, .strings, system, doc, it.lang, stringsCheck, words);
if (ans.why.len > 0) return r.fail(label, ans.why);
const av = std.json.parseFromSliceLeaky(std.json.Value, a, ans.text, .{ .allocate = .alloc_always }) catch return r.fail(label, "answer not JSON");
for (part) |k| {
if (av.object.get(k)) |x| tgt.put(a, k, x.string) catch return;
}
}
const body = nested(a, tgt) catch return r.fail(label, "cannot write the strings");
fa.writeAtomic(c.io, a, it.out_path, body) catch return r.fail(label, "cannot write the strings file");
for (it.keys) |k| r.state.map.put(a, std.mem.concat(a, u8, &.{ "str:", it.lang, ":", k }) catch continue, .{ .src = sha(a, srcm.get(k).?), .out = sha(a, tgt.get(k).?) }) catch {};
saveState(r);
r.done += 1;
out.say(c.io, "ok: {s}: {s} ({d} strings)", .{ r.id, label, it.keys.len });
return;
}
const src = fa.read(c.io, a, it.src_path, CF.max) catch return r.fail(label, "cannot read the source");
const words = keepWords(r, it.lang) catch return r.fail(label, if (r.keep_err.len > 0) r.keep_err else "cannot read the keep-en list");
const system = prompt(r, if (it.kind == .posts) "prompts/translate-md.v1.txt" else "prompts/translate-html.v1.txt", it.lang, inText(a, words, src) catch return) catch return r.fail(label, "kit prompt missing");
const ans = tryChain(r, it.kind, system, src, it.lang, if (it.kind == .posts) mdCheck else htmlCheck, words);
if (ans.why.len > 0) return r.fail(label, ans.why);
const text = std.mem.concat(a, u8, &.{ ans.text, "\n" }) catch return;
fa.writeAtomic(c.io, a, it.out_path, text) catch return r.fail(label, "cannot write the translation");
const key = std.mem.concat(a, u8, &.{ if (it.kind == .posts) "posts" else "pages", ":", it.slug, ":", it.lang }) catch return;
r.state.map.put(a, key, .{ .src = sha(a, src), .out = sha(a, text) }) catch {};
saveState(r);
r.done += 1;
out.say(c.io, "ok: {s}: {s}", .{ r.id, label });
}
pub fn run(init: std.process.Init, rest: []const []const u8) u8 {
var code: u8 = 0;
const c = ctxm.open(init, rest, .root, &code) orelse return code;
var only: ?Kind = null;
if (c.args.get("only")) |o| only = std.meta.stringToEnum(Kind, o) orelse return out.fail(c.io, 2, "usage", "--only must be strings, posts or pages, got '{s}'", .{o});
const slug = c.args.get("slug");
const pick = cb.pickSites(c, true);
if (pick.code != 0) return pick.code;
if (c.live and !c.lock(&code)) return code;
defer c.done();
const info = il.masterList(c.io, c.a, c.cfg.kit_dir) catch &.{};
var planned: usize = 0;
var done: usize = 0;
var failed: usize = 0;
var needs_key = false;
var no_provider = false;
for (pick.ids) |id| {
var d = jl.Diag{};
const site = sr.loadSite(c.io, c.a, c.root, id, &d) catch {
var b: [512]u8 = undefined;
out.err(c.io, "{s}: site config: {s}", .{ id, d.text(&b) });
failed += 1;
continue;
};
if (site.isStub()) continue;
var r = Run{ .c = &c, .a = c.a, .site = site, .id = id, .src_dir = sr.sitePath(c.a, c.root, id, "source") catch return 1, .info = info };
loadState(&r) catch |e| return out.fail(c.io, 1, "down", "{s}: cannot read the translation state (.cache/{s}/state.db): {s}", .{ id, id, @errorName(e) });
const langs = site.langList(c.a) catch return 1;
var items: std.ArrayListUnmanaged(Item) = .empty;
for (langs[1..]) |l| {
if (c.args.get("lang")) |want| if (!std.mem.eql(u8, want, l)) continue;
plan(&r, l, only, slug, &items) catch |e| {
out.err(c.io, "{s}: cannot plan {s}: {s}", .{ id, l, @errorName(e) });
failed += 1;
};
}
if (c.args.get("lang")) |want| {
var known = false;
for (langs[1..]) |l| if (std.mem.eql(u8, l, want)) {
known = true;
};
if (!known) return out.fail(c.io, 2, "usage", "--lang {s} is not one of the other languages of {s}", .{ want, id });
}
planned += items.items.len;
if (items.items.len > 0 and site.translate.provider.len == 0 and site.translate.per_type.strings.len == 0 and site.translate.per_type.posts.len == 0 and site.translate.per_type.pages.len == 0) {
no_provider = true;
out.err(c.io, "{s}: {d} items need a translation but translate.provider is not set\nfix: set translate.provider in sites/{s}/00-config-site.json to a name from translate_providers", .{ id, items.items.len, id });
continue;
}
for (items.items) |it| {
if (!c.live) {
const ch = chain(&r, it.kind);
out.say(c.io, "plan: {s}: {s}{s}{s} -> {s} ({s}) via {s}", .{ id, @tagName(it.kind), if (it.slug.len > 0) "/" else "", it.slug, it.lang, it.why, if (ch.len > 0) ch[0] else "?" });
continue;
}
doItem(&r, it);
}
done += r.done;
failed += r.failed;
if (r.needs_key) needs_key = true;
}
if (!c.live) {
out.say(c.io, "dry-run: {d} translations planned, nothing sent (add --live)", .{planned});
return if (no_provider) out.fail(c.io, 2, "config", "translate.provider missing for some sites", .{}) else 0;
}
if (failed > 0 or no_provider) {
if (needs_key and done == 0) return out.fail(c.io, 4, "dead_session", "translate: {d} done, {d} skipped: a provider key is missing", .{ done, failed });
if (no_provider and done == 0 and failed == 0) return out.fail(c.io, 2, "config", "translate.provider missing", .{});
return out.fail(c.io, if (done > 0) 5 else 1, if (done > 0) "partial" else "down", "translate: {d} done, {d} skipped (nothing half-written)", .{ done, failed });
}
out.say(c.io, "translate: {d} done", .{done});
return 0;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
