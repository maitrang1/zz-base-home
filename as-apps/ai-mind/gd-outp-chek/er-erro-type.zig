// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const CF = .{ .fail = 1, .usag = 2 };
pub const Erro = error{ BadUsage, BadConfig, NoProf, NoInput, TooBig };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.NoProf, error.NoInput, error.TooBig => CF.usag, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) {
error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: gd-outp-chek help" },
error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" },
error.NoProf => .{ .what = "unknown profile", .whyz = "--prof is missing or not in prof_list", .fixz = "run: gd-outp-chek prof (it lists the profiles)" },
error.NoInput => .{ .what = "no text to check", .whyz = "the --file path cannot be read", .fixz = "check the path, or pass --text, or pipe the text in" },
error.TooBig => .{ .what = "text too big", .whyz = "the input is over text_maxz_kb", .fixz = "raise text_maxz_kb in aa-conf-main.json or check a smaller text" },
else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
