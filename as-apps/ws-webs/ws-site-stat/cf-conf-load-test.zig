// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for cf-conf-load.zig
// Flo: alias every decl of the source > run its tests
// I/O: cf-conf-load.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("cf-conf-load.zig");
const jl = zsrc.jl;
const CF = zsrc.CF;
const Encoders = zsrc.Encoders;
const Trash = zsrc.Trash;
const Provider = zsrc.Provider;
const HostLimit = zsrc.HostLimit;
const Dns = zsrc.Dns;
const Limits = zsrc.Limits;
const Config = zsrc.Config;
const TARGETS = zsrc.TARGETS;
const dnsOf = zsrc.dnsOf;
const hostLimit = zsrc.hostLimit;
const envName = zsrc.envName;
const loopback = zsrc.loopback;
const urlOk = zsrc.urlOk;
const bad = zsrc.bad;
const validate = zsrc.validate;
const clkDay = zsrc.clkDay;
const parse = zsrc.parse;
const parseLimits = zsrc.parseLimits;
const provider = zsrc.provider;
test "shipped aa-conf-main.json equals the built-in defaults" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
var d = jl.Diag{};
const shipped = try parse(ar.allocator(), @embedFile("aa-conf-main.json"), &d);
const def = try parse(ar.allocator(), "{}", &d);
try std.testing.expectEqual(def.jobs, shipped.jobs);
try std.testing.expectEqual(def.serve_port, shipped.serve_port);
try std.testing.expectEqualStrings(def.wrangler_path, shipped.wrangler_path);
try std.testing.expectEqualStrings(def.encoder_paths.cwebp, shipped.encoder_paths.cwebp);
try std.testing.expectEqualStrings(def.encoder_paths.avifenc, shipped.encoder_paths.avifenc);
try std.testing.expectEqualStrings(def.encoder_paths.ffmpeg, shipped.encoder_paths.ffmpeg);
try std.testing.expectEqual(def.net_timeout_s, shipped.net_timeout_s);
try std.testing.expectEqual(def.run_budget_s, shipped.run_budget_s);
try std.testing.expectEqual(def.max_file_mib, shipped.max_file_mib);
try std.testing.expectEqualStrings(def.kit_dir, shipped.kit_dir);
try std.testing.expectEqualStrings(def.secrets_dir, shipped.secrets_dir);
try std.testing.expectEqualStrings("~/.zz-base-home-secr/as-apps/ws-webs/ws-site-stat", def.secrets_dir);
try std.testing.expectEqualStrings(def.account_root, shipped.account_root);
try std.testing.expectEqualStrings(def.trash.dir, shipped.trash.dir);
try std.testing.expectEqual(@as(usize, 1), shipped.translate_providers.len);
try std.testing.expectEqualStrings("local-llama", shipped.translate_providers[0].name);
}
test "shipped so-host-limi.json equals the built-in limit table; limits in aa-conf-main.json are refused" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = jl.Diag{};
const shipped = try parseLimits(a, @embedFile("so-host-limi.json"), &d);
const def = Limits{};
try std.testing.expectEqualStrings(def.as_of, shipped.as_of);
try std.testing.expectEqual(def.warn_pct, shipped.warn_pct);
try std.testing.expectEqual(def.sitemap_urls, shipped.sitemap_urls);
try std.testing.expectEqual(def.sitemap_mib, shipped.sitemap_mib);
inline for (.{ "pages", "workers", "netlify", "nginx", "apache", "s3", "github_pages", "plain" }) |f| {
try std.testing.expect(std.meta.eql(@field(def, f), @field(shipped, f)));
const dd = @field(def.dns, f);
const ds = @field(shipped.dns, f);
try std.testing.expectEqual(dd.len, ds.len);
for (dd, ds) |x, y| try std.testing.expectEqualStrings(x, y);
}
try std.testing.expectError(error.ConfigValue, parse(a, "{\"limits\":{}}", &d));
try std.testing.expectEqualStrings("limits", d.key);
try std.testing.expectError(error.ConfigValue, parseLimits(a, "{\"as_of\":\"soon\"}", &d));
}
test "validate refuses out-of-range values and a key pasted into key_env" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var d = jl.Diag{};
try std.testing.expectError(error.ConfigValue, parse(a, "{\"jobs\":0}", &d));
try std.testing.expectEqualStrings("jobs", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"secrets_dir\":\"\"}", &d));
try std.testing.expectEqualStrings("secrets_dir", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"translate_providers\":[{\"name\":\"c\",\"base_url\":\"https://x.test/v1\",\"key_env\":\"sk-live-123\"}]}", &d));
try std.testing.expectEqualStrings("translate_providers.key_env", d.key);
try std.testing.expectError(error.ConfigValue, parse(a, "{\"translate_providers\":[{\"name\":\"c\",\"base_url\":\"http://x.test/v1\",\"key_env\":\"X_KEY\"}]}", &d));
_ = try parse(a, "{\"translate_providers\":[{\"name\":\"c\",\"base_url\":\"http://127.0.0.1:3010/v1\",\"key_env\":\"X_KEY\"}]}", &d);
try std.testing.expect(!loopback("http://127.0.0.1.evil.com/") and loopback("http://localhost:8080/v1"));
try std.testing.expectError(error.ConfigValue, parse(a, "{\"translate_providers\":[{\"name\":\"c\",\"base_url\":\"http://127.0.0.1@evil.test/\"}]}", &d));
try std.testing.expect(envName("CLOUDFLARE_API_TOKEN"));
try std.testing.expect(!envName("cf-token"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
