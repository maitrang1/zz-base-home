// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load and check aa-conf-main.json, defaults if the file is missing
// Flo: read file > parse JSON (unknown key = BadConfig) > check every value > Conf (arena owned)
// I/O: file path (aa-conf-main.json) > Conf struct; jobs = the allowlist, nothing outside it ever runs
// ===================================================================
const std = @import("std");
const CF = .{ .maxz = 65536, .name_maxz = 32, .jobz_maxz = 64 };
pub const JobDef = struct { name: []const u8, argv: []const []const u8 = &.{}, time_seco: u32 = 60 };
pub const Conf = struct { bind_host: []const u8 = "0.0.0.0", port_defa: u16 = 10000, port_envz: []const u8 = "PORT", toke_envz: []const u8 = "RUNN_TOKEN", toke_minz: u32 = 32, conn_maxz: u32 = 8, head_dead_msec: u32 = 10000, outp_maxz: u32 = 16384, jobs: []const JobDef = &.{.{ .name = "ping" }} };
pub fn nameOkay(name: []const u8) bool { if (name.len == 0 or name.len > CF.name_maxz) return false; for (name) |char| { if (!std.ascii.isLower(char) and !std.ascii.isDigit(char) and char != '-') return false; } return true; }
pub fn confParse(allo: std.mem.Allocator, byte: []const u8) !Conf { const conf = std.json.parseFromSliceLeaky(Conf, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return error.BadConfig; try confChek(conf); return conf; }
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !Conf { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |erro| { if (erro == error.FileNotFound) return .{}; return erro; }; return confParse(allo, byte); }
pub fn confChek(conf: Conf) !void { if (conf.bind_host.len == 0 or conf.port_defa == 0 or conf.port_envz.len == 0 or conf.toke_envz.len == 0) return error.BadConfig; if (conf.toke_minz < 16 or conf.toke_minz > 256) return error.BadConfig; if (conf.conn_maxz == 0 or conf.conn_maxz > 64) return error.BadConfig; if (conf.head_dead_msec < 1000 or conf.head_dead_msec > 60000) return error.BadConfig; if (conf.outp_maxz < 256 or conf.outp_maxz > 65536) return error.BadConfig; if (conf.jobs.len == 0 or conf.jobs.len > CF.jobz_maxz) return error.BadConfig; for (conf.jobs, 0..) |job, inde| { if (!nameOkay(job.name) or job.time_seco == 0 or job.time_seco > 3600) return error.BadConfig; for (job.argv) |part| { if (part.len == 0) return error.BadConfig; } for (conf.jobs[0..inde]) |prev| { if (std.mem.eql(u8, prev.name, job.name)) return error.BadConfig; } } }
pub fn jobFind(conf: Conf, name: []const u8) ?JobDef { for (conf.jobs) |job| { if (std.mem.eql(u8, job.name, name)) return job; } return null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
