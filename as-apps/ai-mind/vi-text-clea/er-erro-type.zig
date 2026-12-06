// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Typed errors, exit codes, what-why-fix messages
// Flo: error set > map error to exit code 0-4 > map error to 3-part message
// I/O: anyerror (caller) > u8 exit code + Mesg (stderr text)
// ===================================================================
const logz = @import("lo-logz-line.zig");
const CF = .{ .okay = 0, .fail = 1, .usag = 2, .bloc = 4 };
pub const Erro = error{ BadUsage, BadConfig, BadDict, BadInpt, TooBig, BadFiel, Locked, FileClash };
pub const Mesg = struct { what: []const u8, whyz: []const u8, fixz: []const u8 };
pub fn usag(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: vi-text-clea help"); return error.BadUsage; }
pub fn exitCode(erro: anyerror) u8 { return switch (erro) { error.BadUsage, error.BadConfig, error.BadDict, error.BadInpt, error.TooBig, error.BadFiel => CF.usag, error.Locked, error.FileClash => CF.bloc, else => CF.fail }; }
pub fn mesg(erro: anyerror) Mesg { return switch (erro) { error.BadUsage => .{ .what = "bad usage", .whyz = "unknown command, flag or missing value", .fixz = "run: vi-text-clea help" }, error.BadConfig => .{ .what = "bad config", .whyz = "aa-conf-main.json has a bad or unknown value", .fixz = "fix the key named above or remove the file for defaults" }, error.BadDict => .{ .what = "bad word list", .whyz = "teen_file is missing, not a JSON object of text to text, has an empty word, or has too many rows", .fixz = "fix the file named in teen_file (see CONFIG.md) or set it to empty" }, error.BadInpt => .{ .what = "bad input", .whyz = "clea and chek need exactly one of --text, --in file or --in -; bulk needs --in and --out", .fixz = "pass one source, and make sure the file can be read" }, error.TooBig => .{ .what = "input too big", .whyz = "the text or file is over text_byte_maxz or file_byte_maxz", .fixz = "split it, or raise the limit in aa-conf-main.json" }, error.BadFiel => .{ .what = "bad json field", .whyz = "a bulk line is not a JSON object", .fixz = "feed one JSON object per line (ndjson)" }, error.Locked => .{ .what = "another run is active", .whyz = "run.lock in the data folder is held by a live process", .fixz = "wait for that run to end, then run again" }, error.FileClash => .{ .what = "output file exists", .whyz = "bulk never overwrites a file", .fixz = "pass a new --out path, or move the old file aside by hand" }, else => .{ .what = "failed", .whyz = @errorName(erro), .fixz = "re-run with --json and check status" } }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
