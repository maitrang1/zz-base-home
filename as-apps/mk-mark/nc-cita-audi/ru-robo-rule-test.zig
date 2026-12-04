// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for robots.txt rules
// Flo: no rules allow > our own group beats * > longest rule wins, allow on tie > wildcard and end anchor > comments and case
// I/O: ru-robo-rule.zig only
// Run: zig build test -Dfile=ru-robo-rule-test.zig
// ===================================================================
const std = @import("std"); const robo = @import("ru-robo-rule.zig");
const T = "nc-cita-audi";
test "empty or rule-less robots allow everything" { try std.testing.expect(robo.allow("", T, "/a")); try std.testing.expect(robo.allow("User-agent: *\nDisallow:\n", T, "/a")); try std.testing.expect(robo.allow("Sitemap: /s.xml\n", T, "/a")); }
test "star group disallow, longest match, allow wins a tie" { const text = "User-agent: *\nDisallow: /biz\nAllow: /biz/open\nDisallow: /x\nAllow: /x\n"; try std.testing.expect(!robo.allow(text, T, "/biz/123")); try std.testing.expect(robo.allow(text, T, "/biz/open/1")); try std.testing.expect(robo.allow(text, T, "/x")); try std.testing.expect(robo.allow(text, T, "/other")); }
test "our own group replaces the star group, any case" { const text = "User-agent: *\nDisallow: /\n\nUser-agent: Googlebot\nUser-Agent: NC-CITA-AUDI\nAllow: /biz\nDisallow: /\n"; try std.testing.expect(robo.allow(text, T, "/biz/1")); try std.testing.expect(!robo.allow(text, T, "/home")); try std.testing.expect(!robo.allow("User-agent: *\nDisallow: /\n", T, "/biz")); }
test "wildcard and end anchor" { const text = "User-agent: *\nDisallow: /*.php$\nDisallow: /*?sort=\n"; try std.testing.expect(!robo.allow(text, T, "/a/b.php")); try std.testing.expect(robo.allow(text, T, "/a/b.php?x=1")); try std.testing.expect(!robo.allow(text, T, "/list?sort=new")); try std.testing.expect(robo.pattHits("/a*b*c", "/aXbYc")); try std.testing.expect(!robo.pattHits("/a*b*c*d*e*f*g", "/abcdefg")); }
test "comments, CRLF and spacing are ignored; robots.txt itself is always allowed" { const text = "# top\r\nUser-agent: * # all\r\n  Disallow :  /private  # no\r\n"; try std.testing.expect(!robo.allow(text, T, "/private/1")); try std.testing.expect(robo.allow(text, T, "/public")); try std.testing.expect(robo.allow("User-agent: *\nDisallow: /\n", T, "/robots.txt")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
