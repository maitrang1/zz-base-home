// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: cron jobs, history, folders, status pages
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until cj-cjob-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "jobs_head", .labs = &.{ "Cron jobs", "Cronjobs" } }, .{ .key = "jobz_dtal", .labs = &.{ "Last execution", "Cron job" } }, .{ .key = "jobz_newz", .labs = &.{ "Create cronjob", "Create cron job" } }, .{ .key = "jobz_titl", .labs = &.{"Title"} }, .{ .key = "jobz_urlz", .labs = &.{ "URL", "Address" } }, .{ .key = "jobz_sche", .labs = &.{"Schedule"} }, .{ .key = "jobz_fold", .labs = &.{"Folder"} }, .{ .key = "jobz_save", .labs = &.{ "Save", "Create" } }, .{ .key = "jobz_done", .labs = &.{ "Job saved", "Saved", "Job created" } },
.{ .key = "jobz_edit", .labs = &.{"Edit"} }, .{ .key = "jobz_enab", .labs = &.{ "Enable job", "Enabled" } }, .{ .key = "jobz_runn", .labs = &.{ "Test run", "Run now" } }, .{ .key = "jobz_rund", .labs = &.{ "Test run started", "Run finished" } }, .{ .key = "jobz_clon", .labs = &.{ "Duplicate", "Clone" } }, .{ .key = "jobz_dele", .labs = &.{ "Delete job", "Delete cronjob" } },
.{ .key = "hist_tabz", .labs = &.{"History"} }, .{ .key = "hist_head", .labs = &.{ "Run history", "History list" } }, .{ .key = "next_tabz", .labs = &.{ "Next executions", "Next runs" } }, .{ .key = "next_head", .labs = &.{ "Next run times", "Next executions" } },
.{ .key = "fold_head", .labs = &.{ "Folders", "Folder" } }, .{ .key = "fold_newz", .labs = &.{"New folder"} }, .{ .key = "fold_name", .labs = &.{ "Folder name", "Name of the folder" } }, .{ .key = "fold_save", .labs = &.{"Create folder"} }, .{ .key = "fold_done", .labs = &.{ "Folder created", "Created" } }, .{ .key = "fold_dele", .labs = &.{"Delete folder"} },
.{ .key = "stat_head", .labs = &.{ "Status pages", "Status monitors" } }, .{ .key = "stat_newz", .labs = &.{"New status page"} }, .{ .key = "stat_name", .labs = &.{ "Status page name", "Name of the status page" } }, .{ .key = "stat_save", .labs = &.{"Create status page"} }, .{ .key = "stat_done", .labs = &.{ "Status page created", "Created" } }, .{ .key = "stat_dele", .labs = &.{"Delete status page"} } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
