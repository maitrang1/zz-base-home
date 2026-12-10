// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Move a site to a new domain safely
// Flo: move: preflight > pending record > keep 00-config-site.prev.json > rename .cache then sites/old -> new (rolled back on failure) > new config > stub sites/old (kind redirect, keep_until +365 d, old 00-urls.json) > registry > done ; undo (done or pending): stub to trash > rename back > current config to trash > prev config > registry
// I/O: io, arena, module Config, account root, site id, new domain, now > Done{ old, new, stub } or an error with a reason
// ===================================================================
pub const std = @import("std");
pub const cl = @import("cf-conf-load.zig");
pub const sc = @import("cf-site-conf.zig");
pub const sr = @import("st-site-regi.zig");
pub const jl = @import("pa-json-load.zig");
pub const fa = @import("fs-file-atom.zig");
pub const ds = @import("db-site-stor.zig");
pub const clk = @import("ti-cloc-util.zig");
pub const tm = @import("fs-tras-move.zig");
pub const sn = @import("ru-site-newz.zig");
pub const CF = .{ .keep_days = @as(i64, 365), .prev = "00-config-site.prev.json", .max = @as(usize, 4 << 20) };
pub const MoveErro = error{ BadDomain, SameDomain, Taken, NoSite, IsStub, NoUrls, NoMove, Busy, BadState };
pub const Plan = struct { old: []const u8, new: []const u8, keep_until: []const u8, steps: []const []const u8 };
pub fn keepUntil(a: std.mem.Allocator, now_s: i64) ![]const u8 {
var b: [10]u8 = undefined;
return a.dupe(u8, clk.day(&b, now_s + CF.keep_days * 86400));
}
pub fn taken(io: std.Io, a: std.mem.Allocator, root: []const u8, host: []const u8) !?[]const u8 {
var d = jl.Diag{};
for (try sr.load(io, a, root, &d)) |r| {
if (std.mem.eql(u8, r.id, host)) return r.id;
const s = sr.loadSite(io, a, root, r.id, &d) catch continue;
for (s.domain.aliases) |al| if (std.mem.eql(u8, al, host)) return r.id;
if (std.mem.eql(u8, s.stage.domain, host)) return r.id;
}
if (fa.exists(io, try sr.siteDir(a, root, host))) return host;
return null;
}
pub fn plan(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8, new: []const u8, now_s: i64) !Plan {
if (!sc.hostOk(new)) return MoveErro.BadDomain;
if (std.mem.eql(u8, id, new)) return MoveErro.SameDomain;
var d = jl.Diag{};
const rows = try sr.load(io, a, root, &d);
if (sr.find(rows, id) == null) return MoveErro.NoSite;
const site = sr.loadSite(io, a, root, id, &d) catch return MoveErro.NoSite;
if (site.isStub()) return MoveErro.IsStub;
if (try taken(io, a, root, new)) |_| return MoveErro.Taken;
if (!fa.exists(io, try sr.urlsPath(a, root, id))) return MoveErro.NoUrls;
const keep = try keepUntil(a, now_s);
var steps: std.ArrayListUnmanaged([]const u8) = .empty;
try steps.append(a, try std.mem.concat(a, u8, &.{ "keep sites/", id, "/", CF.prev }));
try steps.append(a, try std.mem.concat(a, u8, &.{ "rename sites/", id, " -> sites/", new, " (site id ", new, ")" }));
try steps.append(a, try std.mem.concat(a, u8, &.{ "set domain.primary = ", new }));
try steps.append(a, try std.mem.concat(a, u8, &.{ "create redirect stub sites/", id, " (301 to https://", new, ", keep until ", keep, ")" }));
try steps.append(a, "rebuild both");
return .{ .old = id, .new = new, .keep_until = keep, .steps = steps.items };
}
pub fn record(io: std.Io, a: std.mem.Allocator, root: []const u8, site: []const u8, old: []const u8, new: []const u8, state: []const u8, now_s: i64) !void {
const db = try ds.openSite(io, a, root, site);
defer db.close();
const st = try db.prep("INSERT INTO domain_move(ts, old, new, stub, state) VALUES(?1, ?2, ?3, ?2, ?4)");
defer st.done();
st.int(1, now_s);
st.text(2, old);
st.text(3, new);
st.text(4, state);
_ = try st.step();
}
pub fn mark(io: std.Io, a: std.mem.Allocator, root: []const u8, site: []const u8, old: []const u8, new: []const u8, state: []const u8) !void {
const db = try ds.openSite(io, a, root, site);
defer db.close();
const st = try db.prep("UPDATE domain_move SET state=?3 WHERE id=(SELECT MAX(id) FROM domain_move WHERE old=?1 AND new=?2 AND state='pending')");
defer st.done();
st.text(1, old);
st.text(2, new);
st.text(3, state);
_ = try st.step();
}
pub fn ren(io: std.Io, from: []const u8, to: []const u8) !void {
try std.Io.Dir.rename(std.Io.Dir.cwd(), from, std.Io.Dir.cwd(), to, io);
}
pub fn move(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8, new: []const u8, now_s: i64) !Plan {
const p = try plan(io, a, root, id, new, now_s);
var d = jl.Diag{};
const old_dir = try sr.siteDir(a, root, id);
const new_dir = try sr.siteDir(a, root, new);
const cfg_text = try fa.read(io, a, try sr.cfgPath(a, root, id), CF.max);
var site = try sc.parse(a, cfg_text, &d);
const urls = try fa.read(io, a, try sr.urlsPath(a, root, id), 64 << 20);
const rows = try a.dupe(sr.Row, try sr.load(io, a, root, &d));
const cache_old = try std.fs.path.join(a, &.{ root, ".cache", id });
const cache_new = try std.fs.path.join(a, &.{ root, ".cache", new });
if (fa.exists(io, cache_new)) return MoveErro.Busy;
try record(io, a, root, id, id, new, "pending", now_s);
try fa.writeAtomic(io, a, try sr.sitePath(a, root, id, CF.prev), cfg_text);
ren(io, cache_old, cache_new) catch {
mark(io, a, root, id, id, new, "failed") catch {};
return MoveErro.Busy;
};
ren(io, old_dir, new_dir) catch {
ren(io, cache_new, cache_old) catch {};
mark(io, a, root, id, id, new, "failed") catch {};
return MoveErro.Busy;
};
site.domain.primary = new;
if (std.mem.eql(u8, site.domain.brand, id)) site.domain.brand = new;
if (site.domain.canonical.len > 0 and std.mem.indexOf(u8, site.domain.canonical, id) != null) site.domain.canonical = "";
try fa.writeAtomic(io, a, try sr.cfgPath(a, root, new), try sc.render(a, site));
var on = true;
for (rows) |*r| if (std.mem.eql(u8, r.id, id)) {
r.id = new;
on = r.enabled;
};
var stub = sc.Site{};
stub.kind = "redirect";
stub.redirect_to = new;
stub.keep_until = p.keep_until;
stub.domain.primary = id;
stub.domain.brand = id;
stub.host = site.host;
stub.host.project = try std.mem.concat(a, u8, &.{ try sn.projectOf(a, id), "-stub" });
if (stub.host.project.len > 58) stub.host.project = stub.host.project[0..58];
try fa.writeAtomic(io, a, try sr.cfgPath(a, root, id), try sc.render(a, stub));
try fa.writeAtomic(io, a, try sr.urlsPath(a, root, id), urls);
var next: std.ArrayListUnmanaged(sr.Row) = .empty;
try next.appendSlice(a, rows);
try next.append(a, .{ .id = id, .enabled = on });
try sr.save(io, a, root, next.items);
try mark(io, a, root, new, id, new, "done");
return p;
}
pub const Undone = struct { old: []const u8, new: []const u8, trashed: usize };
pub fn undo(io: std.Io, a: std.mem.Allocator, cfg: cl.Config, root: []const u8, id: []const u8, now_s: i64) !Undone {
var d = jl.Diag{};
const db = (try ds.peekSite(a, root, id)) orelse return MoveErro.NoMove;
var old: []const u8 = "";
var mid: i64 = 0;
{
defer db.close();
const st = try db.prep("SELECT id, old FROM domain_move WHERE new=?1 AND state IN ('done','pending') ORDER BY id DESC LIMIT 1");
defer st.done();
st.text(1, id);
if (!try st.step()) return MoveErro.NoMove;
mid = st.colInt(0);
old = try st.colDup(a, 1);
}
const new_dir = try sr.siteDir(a, root, id);
const old_dir = try sr.siteDir(a, root, old);
const moved_dir = fa.exists(io, new_dir);
const prev_path = try sr.sitePath(a, root, if (moved_dir) id else old, CF.prev);
const prev = (try fa.readOpt(io, a, prev_path, CF.max)) orelse return MoveErro.BadState;
_ = try sc.parse(a, prev, &d);
var gone: std.ArrayListUnmanaged([]const u8) = .empty;
if (moved_dir and fa.exists(io, old_dir)) {
const s = sr.loadSite(io, a, root, old, &d) catch return MoveErro.BadState;
if (!s.isStub()) return MoveErro.Busy;
try gone.append(a, try std.mem.concat(a, u8, &.{ "sites/", old }));
}
const cache_new = try std.fs.path.join(a, &.{ root, ".cache", id });
const cache_old = try std.fs.path.join(a, &.{ root, ".cache", old });
if (fa.exists(io, cache_new) and fa.exists(io, cache_old)) try gone.append(a, try std.mem.concat(a, u8, &.{ ".cache/", old }));
const t = tm.batch(io, a, cfg, root, "domain-undo", root, gone.items, now_s);
if (t.failed > 0) return MoveErro.Busy;
if (moved_dir) ren(io, new_dir, old_dir) catch return MoveErro.Busy;
if (fa.exists(io, cache_new)) ren(io, cache_new, cache_old) catch return MoveErro.Busy;
const cur = if (fa.exists(io, try sr.cfgPath(a, root, old))) tm.batch(io, a, cfg, root, "domain-undo", old_dir, &.{"00-config-site.json"}, now_s) else tm.Moved{};
if (cur.failed > 0) return MoveErro.Busy;
try fa.writeAtomic(io, a, try sr.cfgPath(a, root, old), prev);
const listed = try sr.load(io, a, root, &d);
if (sr.find(listed, id) != null) {
var keep: std.ArrayListUnmanaged(sr.Row) = .empty;
for (listed) |r| {
if (std.mem.eql(u8, r.id, old)) continue;
try keep.append(a, if (std.mem.eql(u8, r.id, id)) .{ .id = old, .enabled = r.enabled } else r);
}
try sr.save(io, a, root, keep.items);
}
const db2 = try ds.openSite(io, a, root, old);
defer db2.close();
const up = try db2.prep("UPDATE domain_move SET state='undone' WHERE id=?1");
defer up.done();
up.int(1, mid);
_ = try up.step();
return .{ .old = old, .new = id, .trashed = t.moved + cur.moved };
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
