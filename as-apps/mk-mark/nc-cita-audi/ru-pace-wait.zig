// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Human-like wait between calls to one host
// Flo: log-logistic draw around the median > clamp to min and max > per host: sleep until the next allowed time > set the next time after each call
// I/O: Random + median/min/max ms (caller) > wait in ms; Pace keeps one next-time per host (arena owned)
// ===================================================================
const std = @import("std");
const CF = .{ .shap = 4.0, .edge = 0.000001 };
pub fn dela(rand: std.Random, medi: u32, minz: u32, maxz: u32) u32 { const unit = std.math.clamp(rand.float(f64), CF.edge, 1.0 - CF.edge); const draw = @as(f64, @floatFromInt(medi)) * std.math.pow(f64, unit / (1.0 - unit), 1.0 / CF.shap); const clmp = std.math.clamp(draw, @as(f64, @floatFromInt(minz)), @as(f64, @floatFromInt(maxz))); return @intFromFloat(clmp); }
const Next = struct { host: []const u8, mill: i64 };
pub const Pace = struct { list: std.ArrayList(Next) = .empty, wait_mill: u64 = 0,
fn find(self: *Pace, host: []const u8) ?*Next { for (self.list.items) |*each| { if (std.mem.eql(u8, each.host, host)) return each; } return null; }
pub fn before(self: *Pace, iozz: std.Io, host: []const u8) void { const next = self.find(host) orelse return; const nowz = nowMill(iozz); if (next.mill <= nowz) return; const gapz: u64 = @intCast(next.mill - nowz); self.wait_mill += gapz; std.Io.sleep(iozz, .fromMilliseconds(@intCast(gapz)), .awake) catch {}; }
pub fn after(self: *Pace, allo: std.mem.Allocator, iozz: std.Io, host: []const u8, gapz: u32) !void { const mill = nowMill(iozz) + gapz; if (self.find(host)) |next| { next.mill = mill; return; } try self.list.append(allo, .{ .host = try allo.dupe(u8, host), .mill = mill }); } };
pub fn nowMill(iozz: std.Io) i64 { return @intCast(std.Io.Clock.awake.now(iozz).toMilliseconds()); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
