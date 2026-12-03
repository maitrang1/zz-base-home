// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Guards that gate every write before any call
// Flo: no all-closed week > no empty-and-wiping surprise > per-day and per-week write caps (0 = deny) > first failing guard wins
// I/O: Conf + part + payload facts + cap counts (caller) > Verd (pass, short code, plain reason)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const hol = @import("ru-hour-load.zig"); const ledg = @import("st-ledg-file.zig");
pub const Part = enum { regu, spec, attr };
pub const Verd = struct { pass: bool, code: []const u8 = "", why: []const u8 = "" };
pub fn weekOpen(week: [7][]const hol.Slot) bool { for (week) |slots| { if (slots.len > 0) return true; } return false; }
pub fn check(conf: cfgz.Conf, part: Part, week: ?[7][]const hol.Slot, caps: ledg.Caps) Verd { if (part == .regu) { const wekz = week orelse return .{ .pass = false, .code = "empt", .why = "no week to write" }; if (!weekOpen(wekz)) return .{ .pass = false, .code = "allc", .why = "all 7 days closed: this tool never closes a business, use the Google profile page" }; } if (caps.dayz >= conf.writ_dayz_maxz) return .{ .pass = false, .code = "capd", .why = "day cap reached for this location (writ_dayz_maxz)" }; if (caps.wekz >= conf.writ_wekz_maxz) return .{ .pass = false, .code = "capw", .why = "week cap reached for this location (writ_wekz_maxz)" }; return .{ .pass = true }; }
pub fn tagOf(part: Part) []const u8 { return switch (part) { .regu => "regu", .spec => "spec", .attr => "attr" }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
