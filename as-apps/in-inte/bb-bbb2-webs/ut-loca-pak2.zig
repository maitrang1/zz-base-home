// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: Workers, cron triggers, domains, storage
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until bb-bbb2-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "wkrs_head", .labs = &.{ "Workers & Pages", "Overview" } }, .{ .key = "wkrz_dtal", .labs = &.{ "Deployments", "Settings" } }, .{ .key = "wkrz_newz", .labs = &.{ "Create application", "Create" } }, .{ .key = "wkrz_hell", .labs = &.{ "Start with Hello World!", "Hello World" } }, .{ .key = "wkrz_name", .labs = &.{ "Worker name", "Name" } }, .{ .key = "wkrz_depl", .labs = &.{"Deploy"} }, .{ .key = "wkrz_done", .labs = &.{ "Your Worker is deployed", "Success!" } }, .{ .key = "wkrz_dele", .labs = &.{ "Delete Worker", "Delete" } },
.{ .key = "depl_tabz", .labs = &.{"Deployments"} }, .{ .key = "depl_head", .labs = &.{ "Version History", "Active Deployment" } }, .{ .key = "roll_butt", .labs = &.{"Rollback"} }, .{ .key = "roll_conf", .labs = &.{"Confirm rollback"} }, .{ .key = "roll_done", .labs = &.{ "Rolled back", "Rollback complete" } },
.{ .key = "sett_tabz", .labs = &.{"Settings"} }, .{ .key = "logs_tabz", .labs = &.{"Logs"} }, .{ .key = "logs_head", .labs = &.{ "Observability", "Log entries" } }, .{ .key = "metr_tabz", .labs = &.{"Metrics"} }, .{ .key = "metr_head", .labs = &.{ "Requests", "CPU time" } }, .{ .key = "vars_head", .labs = &.{ "Variables and Secrets", "Variables" } },
.{ .key = "logs_togg", .labs = &.{ "Workers Logs", "Enable Workers Logs" } }, .{ .key = "logs_save", .labs = &.{ "Save settings", "Save" } }, .{ .key = "logs_done", .labs = &.{ "Settings saved", "Saved" } },
.{ .key = "cron_head", .labs = &.{ "Cron Triggers", "Trigger Events" } }, .{ .key = "cron_newz", .labs = &.{"Add Cron Trigger"} }, .{ .key = "cron_expr", .labs = &.{ "Cron expression", "Cron schedule" } }, .{ .key = "cron_save", .labs = &.{ "Add trigger", "Save" } }, .{ .key = "cron_done", .labs = &.{ "Cron Trigger added", "Trigger added" } }, .{ .key = "cron_dele", .labs = &.{"Delete Cron Trigger"} }, .{ .key = "cron_conf", .labs = &.{ "Delete Trigger", "Confirm" } },
.{ .key = "domn_head", .labs = &.{ "Domains & Routes", "Custom Domains" } }, .{ .key = "domn_newz", .labs = &.{ "Add Custom Domain", "Add" } }, .{ .key = "domn_name", .labs = &.{ "Domain name", "Domain" } }, .{ .key = "domn_save", .labs = &.{ "Add domain", "Save" } }, .{ .key = "domn_done", .labs = &.{ "Custom domain added", "DNS records" } }, .{ .key = "domn_dele", .labs = &.{"Delete Domain"} }, .{ .key = "domn_conf", .labs = &.{ "Remove Domain", "Confirm" } },
.{ .key = "kvlz_head", .labs = &.{ "Workers KV", "KV" } }, .{ .key = "d1sz_head", .labs = &.{ "D1 SQL Database", "D1" } }, .{ .key = "d1sz_dele", .labs = &.{ "Delete database", "Delete D1" } }, .{ .key = "r2zz_head", .labs = &.{ "R2 Object Storage", "R2 Overview" } }, .{ .key = "queu_head", .labs = &.{"Queues"} } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
