// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for nt-http-requ.zig (pure helpers; the socket parse is covered by sv-serv-loop-test.zig)
// Flo: path split > query lookup > error to status map
// I/O: text > slices
// ===================================================================
const std = @import("std"); const http = @import("nt-http-requ.zig");
test "pathOnly and pathQuer split at the first question mark" { try std.testing.expectEqualStrings("/run/ping", http.pathOnly("/run/ping?wait=0&tick=a")); try std.testing.expectEqualStrings("wait=0&tick=a", http.pathQuer("/run/ping?wait=0&tick=a")); try std.testing.expectEqualStrings("/ping", http.pathOnly("/ping")); try std.testing.expectEqualStrings("", http.pathQuer("/ping")); }
test "querValu finds a key and skips lookalikes" { try std.testing.expectEqualStrings("0", http.querValu("wait=0&tick=a", "wait").?); try std.testing.expectEqualStrings("a", http.querValu("wait=0&tick=a", "tick").?); try std.testing.expect(http.querValu("xwait=0", "wait") == null); try std.testing.expect(http.querValu("", "wait") == null); try std.testing.expect(http.querValu("wait", "wait") == null); }
test "statErro maps each parse error, a closed socket gets no reply" { try std.testing.expect(http.statErro(error.Closed) == null); try std.testing.expectEqual(@as(u16, 400), http.statErro(error.BadRequest).?.code); try std.testing.expectEqual(@as(u16, 414), http.statErro(error.UriTooLong).?.code); try std.testing.expectEqual(@as(u16, 431), http.statErro(error.HeadersTooLarge).?.code); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
