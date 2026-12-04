// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for cf-site-conf.zig
// Flo: alias every decl of the source > run its tests
// I/O: cf-site-conf.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("cf-site-conf.zig");
const jl = zsrc.jl;
const cl = zsrc.cl;
const clk = zsrc.clk;
const fa = zsrc.fa;
const CF = zsrc.CF;
const Domain = zsrc.Domain;
const HostOpts = zsrc.HostOpts;
const Host = zsrc.Host;
const Stage = zsrc.Stage;
const Langs = zsrc.Langs;
const Cache = zsrc.Cache;
const Security = zsrc.Security;
const Media = zsrc.Media;
const Markdown = zsrc.Markdown;
const Org = zsrc.Org;
const Seo = zsrc.Seo;
const PerType = zsrc.PerType;
const Translate = zsrc.Translate;
const Rebuild = zsrc.Rebuild;
const Deploy = zsrc.Deploy;
const Workers = zsrc.Workers;
const Social = zsrc.Social;
const Reviews = zsrc.Reviews;
const Contact = zsrc.Contact;
const SIDE_BLOCKS = zsrc.SIDE_BLOCKS;
const SideHtml = zsrc.SideHtml;
const Lists = zsrc.Lists;
const Site = zsrc.Site;
const STEPS = zsrc.STEPS;
const IGNORABLE = zsrc.IGNORABLE;
const WWW = zsrc.WWW;
const CSP = zsrc.CSP;
const FORMATS = zsrc.FORMATS;
const ENCODERS = zsrc.ENCODERS;
const oneOf = zsrc.oneOf;
const hostOk = zsrc.hostOk;
const langOk = zsrc.langOk;
const nameOk = zsrc.nameOk;
const reservedPath = zsrc.reservedPath;
const bad = zsrc.bad;
const validate = zsrc.validate;
const parse = zsrc.parse;
const render = zsrc.render;
test "a minimal site config parses with defaults; origin follows www" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = jl.Diag{};
var s = try parse(a, "{\"domain\":{\"primary\":\"shop.example.com\"},\"langs\":{\"default\":\"en\",\"list\":[\"vi\",\"en\"]}}", &d);
try std.testing.expectEqualStrings("https://shop.example.com", try s.origin(a));
s.domain.www = "to_www";
try std.testing.expectEqualStrings("https://www.shop.example.com", try s.origin(a));
const ll = try s.langList(a);
try std.testing.expectEqual(@as(usize, 2), ll.len);
try std.testing.expectEqualStrings("vi", ll[1]);
const again = try parse(a, try render(a, s), &d);
try std.testing.expectEqualStrings("to_www", again.domain.www);
try std.testing.expectEqual(@as(usize, 3), again.media.widths.len);
}
test "validate names the bad key" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = jl.Diag{};
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"Bad_Host\"}}", &d));
try std.testing.expectEqualStrings("domain.primary", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"host\":{\"target\":\"ftp\"}}", &d));
try std.testing.expectEqualStrings("host.target", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"deploy\":{\"token_env\":\"abc-123\"}}", &d));
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"kind\":\"redirect\"}", &d));
try std.testing.expectEqualStrings("redirect_to", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"base_css\":[\"x.js\"]}", &d));
try std.testing.expectEqualStrings("base_css", d.key);
try std.testing.expectError(error.UnknownField, parse(a, "{\"domian\":{}}", &d));
try std.testing.expectEqualStrings("domian", d.key);
}
test "contact: a phone is digits and + ( ) . - only, an email has one @ and no markup" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = jl.Diag{};
const ok = try parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"contact\":{\"phone\":\"+84 (0) 912.345-678\",\"email\":\"hi@a.com\"}}", &d);
try std.testing.expectEqualStrings("hi@a.com", ok.contact.email);
const t2 = try parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"contact\":{\"phone\":\"0944-255-874\",\"tel\":\"+84 944 255 874\"}}", &d);
try std.testing.expectEqualStrings("+84 944 255 874", t2.contact.tel);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"contact\":{\"tel\":\"tel:1\"}}", &d));
try std.testing.expectEqualStrings("contact.tel", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"contact\":{\"phone\":\"tel:123\"}}", &d));
try std.testing.expectEqualStrings("contact.phone", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"contact\":{\"email\":\"a@b.com?subject=x\"}}", &d));
try std.testing.expectError(error.ConfigValue, parse(a, "{\"domain\":{\"primary\":\"a.com\"},\"contact\":{\"email\":\"<x>@b.com\"}}", &d));
try std.testing.expectEqualStrings("contact.email", d.key);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
