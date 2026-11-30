// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Same tick id twice runs once
// Flo: hash the id > scan the ring > hit = duplicate, miss = store (oldest slot is overwritten)
// I/O: tick id text > bool (true = seen before); memory only, a cold start forgets everything
// ===================================================================
const std = @import("std");
pub const Dedu = struct { ring: [256]u64 = @splat(0), next: usize = 0, mute: std.Io.Mutex = .init };
pub fn seenChec(self: *Dedu, iozz: std.Io, idzz: []const u8) bool { const hash = std.hash.Wyhash.hash(1, idzz) | 1; self.mute.lock(iozz) catch return false; defer self.mute.unlock(iozz); for (self.ring) |item| { if (item == hash) return true; } self.ring[self.next] = hash; self.next = (self.next + 1) % self.ring.len; return false; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
