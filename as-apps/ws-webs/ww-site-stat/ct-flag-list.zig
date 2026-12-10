// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The one list of every flag the app knows
// Flo: const lists, read by root-dispatch.zig (unknown-flag check) and app-ctx.zig (parse)
// I/O: none > SWITCHES, VALUES
// ===================================================================
pub const std = @import("std");
pub const SWITCHES = [_][]const u8{ "live", "prod", "json", "quiet", "dry-run", "no-input", "yes", "help", "version", "core", "stage", "undo", "no-posts" };
pub const VALUES = [_][]const u8{ "config", "secrets", "account-root", "site", "jobs", "slug", "target", "to", "lang", "only", "starter", "from", "port", "max", "out" };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
