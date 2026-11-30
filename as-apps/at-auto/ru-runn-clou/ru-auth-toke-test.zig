// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-auth-toke.zig
// Flo: right token passes > every wrong shape fails
// I/O: expected token + header value > bool
// ===================================================================
const std = @import("std"); const auth = @import("ru-auth-toke.zig");
const TOKE = "0123456789abcdef0123456789abcdef";
test "the right token passes" { try std.testing.expect(auth.tokeOkay(TOKE, "Bearer " ++ TOKE)); try std.testing.expect(auth.tokeOkay(TOKE, "bearer " ++ TOKE)); try std.testing.expect(auth.tokeOkay(TOKE, "Bearer  " ++ TOKE ++ " ")); }
test "missing header, wrong scheme, wrong token fail" { try std.testing.expect(!auth.tokeOkay(TOKE, null)); try std.testing.expect(!auth.tokeOkay(TOKE, "")); try std.testing.expect(!auth.tokeOkay(TOKE, TOKE)); try std.testing.expect(!auth.tokeOkay(TOKE, "Basic " ++ TOKE)); try std.testing.expect(!auth.tokeOkay(TOKE, "Bearer 0123456789abcdef0123456789abcdeg")); try std.testing.expect(!auth.tokeOkay(TOKE, "Bearer ")); }
test "prefix and extension of the token fail" { try std.testing.expect(!auth.tokeOkay(TOKE, "Bearer " ++ TOKE ++ "x")); try std.testing.expect(!auth.tokeOkay(TOKE, "Bearer " ++ TOKE[0 .. TOKE.len - 1])); }
test "an empty expected token never matches, even an empty one" { try std.testing.expect(!auth.tokeOkay("", "Bearer ")); try std.testing.expect(!auth.tokeOkay("", "Bearer x")); try std.testing.expect(!auth.tokeOkay("", null)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
