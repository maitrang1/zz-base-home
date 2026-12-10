// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Find one rule's candidates: files under its folder that fit the pattern and are older than its days; live SQLite files and locks never count; symlinks and .git / zz-dele-auto folders are skipped
// Flo: open folder (missing = a note, not an error) > walk (sub-folders only when recu) > fit + keep + age > oldest first > cap maxz
// I/O: folder (absolute) + Rule + now > Scan (arena owned); read-only
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const rm = @import("ru-rule-matc.zig");
const CF = .{ .dayz = 86_400_000 };
pub const Cand = struct { rela: []const u8, absz: []const u8, size: u64, mtim: i64 };
pub const Scan = struct { seen: usize = 0, keep: usize = 0, more: usize = 0, cands: []const Cand = &.{}, note: []const u8 = "" };
fn skipDir(name: []const u8) bool { return std.mem.eql(u8, name, ".git") or std.mem.eql(u8, name, "zz-dele-auto"); }
fn older(_: void, one: Cand, two: Cand) bool { if (one.mtim != two.mtim) return one.mtim < two.mtim; return std.mem.lessThan(u8, one.rela, two.rela); }
pub fn scanRule(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, rule: cfgz.Rule, nowz: i64) !Scan { var outp: Scan = .{}; var dirz = std.Io.Dir.cwd().openDir(iozz, root, .{ .iterate = true }) catch |err3| switch (err3) { error.FileNotFound, error.NotDir => return .{ .note = "folder not found" }, else => return err3 }; defer dirz.close(iozz); var walk = try dirz.walk(allo); defer walk.deinit(); var list: std.ArrayList(Cand) = .empty; const edge = nowz - @as(i64, rule.days) * CF.dayz;
while (try walk.next(iozz)) |ent| { if (ent.kind == .directory) { if (!rule.recu or skipDir(ent.basename)) walk.leave(iozz); continue; } if (ent.kind != .file) continue; outp.seen += 1; if (!rm.nameFits(rule.patt, ent.basename)) continue; if (rm.keepHard(ent.basename)) { outp.keep += 1; continue; } const stat = ent.dir.statFile(iozz, ent.basename, .{ .follow_symlinks = false }) catch continue; if (stat.kind != .file) continue; const mtim = stat.mtime.toMilliseconds(); if (mtim >= edge) continue; try list.append(allo, .{ .rela = try allo.dupe(u8, ent.path), .absz = try std.fs.path.join(allo, &.{ root, ent.path }), .size = stat.size, .mtim = mtim }); }
std.mem.sort(Cand, list.items, {}, older); if (list.items.len > rule.maxz) { outp.more = list.items.len - rule.maxz; outp.cands = list.items[0..rule.maxz]; } else outp.cands = list.items; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
