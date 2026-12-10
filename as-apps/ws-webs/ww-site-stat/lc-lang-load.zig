// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load site languages and strings with fallback
// Flo: kit langs.json > site langs must be listed there > strings: source/i18n/<default>.json + source/i18n/langs/<code>.json > flatten "a.b" keys > get(lang,key) with fallback count
// I/O: io, arena, site source folder, Site, kit_dir > I18n{ langs, get(), prefix(), dir(), missing count }
// ===================================================================
pub const std = @import("std");
pub const fa = @import("fs-file-atom.zig");
pub const kd = @import("st-kitz-data.zig");
pub const sc = @import("cf-site-conf.zig");
pub const CF = .{ .max = @as(usize, 4 << 20), .keep_missing = @as(usize, 8) };
pub const LangInfo = struct { code: []const u8, name: []const u8, dir: []const u8 = "ltr" };
pub const Strings = std.StringHashMapUnmanaged([]const u8);
pub const LoadErro = error{ UnknownLang, BadStrings };
pub const I18n = struct {
a: std.mem.Allocator,
default: []const u8,
langs: []const []const u8,
info: []const LangInfo,
per: std.StringHashMapUnmanaged(Strings) = .empty,
kit: Strings = .empty,
missing: usize = 0,
missing_keys: std.ArrayListUnmanaged([]const u8) = .empty,
lang: []const u8 = "",
en_keys: []const []const u8 = &.{},
fn note(i: *I18n, lang: []const u8, key: []const u8) void {
i.missing += 1;
if (i.missing_keys.items.len < CF.keep_missing) i.missing_keys.append(i.a, std.mem.concat(i.a, u8, &.{ lang, ":", key }) catch return) catch {};
}
pub fn get(i: *I18n, lang: []const u8, key: []const u8) ?[]const u8 {
if (!std.mem.eql(u8, lang, i.default) and locked(i.en_keys, key)) {
if (i.per.getPtr(i.default)) |m| if (m.get(key)) |v| return v;
return i.kit.get(key);
}
if (i.per.getPtr(lang)) |m| if (m.get(key)) |v| return v;
if (!std.mem.eql(u8, lang, i.default)) {
if (i.per.getPtr(i.default)) |m| if (m.get(key)) |v| {
i.note(lang, key);
return v;
};
}
if (i.kit.get(key)) |v| {
i.note(lang, key);
return v;
}
return null;
}
pub fn prefix(i: *const I18n, lang: []const u8) []const u8 {
if (std.mem.eql(u8, lang, i.default)) return "";
return std.mem.concat(i.a, u8, &.{ "/", lang }) catch "";
}
pub fn infoOf(i: *const I18n, lang: []const u8) LangInfo {
for (i.info) |l| if (std.mem.eql(u8, l.code, lang)) return l;
return .{ .code = lang, .name = lang };
}
pub fn has(i: *const I18n, key: []const u8) bool {
return i.kit.contains(key) or (if (i.per.getPtr(i.default)) |m| m.contains(key) else false);
}
};
pub fn flatten(a: std.mem.Allocator, prefix: []const u8, v: std.json.Value, out: *Strings) !void {
switch (v) {
.object => |o| {
var it = o.iterator();
while (it.next()) |e| {
const k = if (prefix.len == 0) e.key_ptr.* else try std.mem.concat(a, u8, &.{ prefix, ".", e.key_ptr.* });
try flatten(a, k, e.value_ptr.*, out);
}
},
.string => |s| try out.put(a, prefix, s),
else => return LoadErro.BadStrings,
}
}
pub fn locked(en_keys: []const []const u8, key: []const u8) bool {
const g = key[0 .. std.mem.indexOfScalar(u8, key, '.') orelse key.len];
for (en_keys) |k| if (std.mem.eql(u8, k, g)) return true;
return false;
}
pub fn parseStrings(a: std.mem.Allocator, text: []const u8) !Strings {
const t = if (std.mem.startsWith(u8, text, "\xEF\xBB\xBF")) text[3..] else text;
const v = std.json.parseFromSliceLeaky(std.json.Value, a, t, .{ .allocate = .alloc_always }) catch return LoadErro.BadStrings;
var m: Strings = .empty;
try flatten(a, "", v, &m);
return m;
}
pub fn masterList(io: std.Io, a: std.mem.Allocator, kit_dir: []const u8) ![]const LangInfo {
const text = (try kd.get(io, a, kit_dir, "i18n/langs.json")) orelse return &.{};
return std.json.parseFromSliceLeaky([]LangInfo, a, text, .{ .allocate = .alloc_always });
}
pub fn stringsPath(a: std.mem.Allocator, src_dir: []const u8, default: []const u8, lang: []const u8) ![]u8 {
if (std.mem.eql(u8, lang, default)) return fa.under(a, src_dir, try std.mem.concat(a, u8, &.{ "i18n/", lang, ".json" }));
return fa.under(a, src_dir, try std.mem.concat(a, u8, &.{ "i18n/langs/", lang, ".json" }));
}
pub fn load(io: std.Io, a: std.mem.Allocator, src_dir: []const u8, site: sc.Site, kit_dir: []const u8, bad: *[]const u8) !I18n {
const info = try masterList(io, a, kit_dir);
const langs = try site.langList(a);
for (langs) |l| {
var known = false;
for (info) |m| if (std.mem.eql(u8, m.code, l)) {
known = true;
};
if (!known) {
bad.* = l;
return LoadErro.UnknownLang;
}
}
var i = I18n{ .a = a, .default = site.langs.default, .langs = langs, .info = info, .en_keys = site.translate.en_keys };
if (try kd.get(io, a, kit_dir, "i18n/en.json")) |k| i.kit = parseStrings(a, k) catch {
bad.* = "kit i18n/en.json";
return LoadErro.BadStrings;
};
for (langs) |l| {
const p = try stringsPath(a, src_dir, site.langs.default, l);
const text = (try fa.readOpt(io, a, p, CF.max)) orelse continue;
const m = parseStrings(a, text) catch {
bad.* = p;
return LoadErro.BadStrings;
};
try i.per.put(a, l, m);
}
return i;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
