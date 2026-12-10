// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the link guard: only https (or http when allowed) to a listed host or its subdomain, no user info, no look-alike hosts
// Flo: Conf + link > hostAllowed > yes / no
// I/O: pure
// Run: zig build test -Dfile=ru-copy-file-test.zig
// ===================================================================
const std = @import("std"); const cp = @import("ru-copy-file.zig"); const cfgz = @import("cf-conf-load.zig");
const tt = std.testing;
test "Zalo CDN links pass, look-alikes and other hosts do not" { const conf: cfgz.Conf = .{}; try tt.expect(cp.hostAllowed(conf, "https://photo-stal-26.zdn.vn/no/jxl/2cc/2aO.jxl?jxlstatus=1")); try tt.expect(cp.hostAllowed(conf, "https://f2-brcast-msg-photo.zadn.vn/800/50.jpg")); try tt.expect(cp.hostAllowed(conf, "https://zdn.vn/x")); try tt.expect(cp.hostAllowed(conf, "https://PHOTO.ZDN.VN/x"));
try tt.expect(!cp.hostAllowed(conf, "https://evilzdn.vn/x")); try tt.expect(!cp.hostAllowed(conf, "https://zdn.vn.evil.com/x")); try tt.expect(!cp.hostAllowed(conf, "https://example.com/zdn.vn")); try tt.expect(!cp.hostAllowed(conf, "https://user:pw@photo.zdn.vn/x")); try tt.expect(!cp.hostAllowed(conf, "not a link")); try tt.expect(!cp.hostAllowed(conf, "")); }
test "plain http only when plai_http; other schemes never" { var conf: cfgz.Conf = .{}; try tt.expect(!cp.hostAllowed(conf, "http://photo.zdn.vn/x")); conf.plai_http = true; try tt.expect(cp.hostAllowed(conf, "http://photo.zdn.vn/x")); try tt.expect(!cp.hostAllowed(conf, "ftp://photo.zdn.vn/x")); try tt.expect(!cp.hostAllowed(conf, "file:///etc/passwd")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
