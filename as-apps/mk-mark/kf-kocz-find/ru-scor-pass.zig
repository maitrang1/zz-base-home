// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Score creators against briefs and save the scores
// Flo: load briefs (all or one) > fold their words once > per creator score each brief > upsert the score row > count outcomes
// I/O: Dbzz + Conf + now ms (caller) > Pcnt counts; score rows written in the caller's transaction
// ===================================================================
const std = @import("std"); const sqli = @import("st-find-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const calc = @import("ru-scor-calc.zig"); const brie2 = @import("ru-brie-pars.zig"); const bsto = @import("st-find-brie.zig"); const csto = @import("st-find-cand.zig"); const ssto = @import("st-find-scor.zig"); const type3 = @import("st-find-type.zig");
const CF = .{ .page = 500 };
pub const Named = struct { name: []const u8, prep: calc.Prep };
pub const Pcnt = struct { rows: u64 = 0, scored: u64 = 0, created: u64 = 0, changed: u64 = 0, same: u64 = 0, flips: u64 = 0 };
pub fn prepAll(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, only: []const u8) ![]Named { var outp: std.ArrayList(Named) = .empty; if (only.len > 0) { const row = (try bsto.get(dbzz, allo, only)) orelse return error.NoBrie; try outp.append(allo, .{ .name = row.name, .prep = try calc.prepMake(allo, try brie2.brieLoad(allo, row.body)) }); return outp.items; } for (try bsto.all(dbzz, allo)) |row| try outp.append(allo, .{ .name = row.name, .prep = try calc.prepMake(allo, try brie2.brieLoad(allo, row.body)) }); return outp.items; }
pub fn scoreCand(dbzz: *sqli.Dbzz, rowa: std.mem.Allocator, conf: cfgz.Conf, named: []const Named, cnd: type3.Cand, nowz: i64, pc: *Pcnt) !void { for (named) |item| { const res = try calc.scoreOne(rowa, conf, item.prep, cnd); const upz = try ssto.upsert(dbzz, rowa, cnd.keyz, item.name, res, nowz); pc.scored += 1; switch (upz.kind) { .created => pc.created += 1, .changed => pc.changed += 1, .same => pc.same += 1 } if (upz.flip) pc.flips += 1; } }
pub fn passAll(gpaz: std.mem.Allocator, dbzz: *sqli.Dbzz, conf: cfgz.Conf, named: []const Named, nowz: i64) !Pcnt { var pc: Pcnt = .{}; if (named.len == 0) return pc; var pagz = std.heap.ArenaAllocator.init(gpaz); defer pagz.deinit(); var rowz = std.heap.ArenaAllocator.init(gpaz); defer rowz.deinit(); var last: i64 = 0; while (true) { _ = pagz.reset(.retain_capacity); const rows = try csto.page(dbzz, pagz.allocator(), last, CF.page); if (rows.len == 0) break; for (rows) |cnd| { _ = rowz.reset(.retain_capacity); pc.rows += 1; try scoreCand(dbzz, rowz.allocator(), conf, named, cnd, nowz, &pc); last = cnd.keyz; } } return pc; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
