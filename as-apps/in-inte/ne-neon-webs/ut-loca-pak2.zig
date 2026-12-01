// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: projects, branches, databases, roles, settings
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until ne-neon-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "proj_head", .labs = &.{ "Projects", "Your projects" } }, .{ .key = "proj_dash", .labs = &.{ "Dashboard", "Overview" } }, .{ .key = "proj_newz", .labs = &.{ "New project", "Create project" } }, .{ .key = "proj_name", .labs = &.{ "Project name", "Name" } }, .{ .key = "proj_save", .labs = &.{"Create project"} }, .{ .key = "proj_done", .labs = &.{ "Project created", "is ready" } }, .{ .key = "proj_dele", .labs = &.{"Delete project"} },
.{ .key = "sett_side", .labs = &.{"Settings"} }, .{ .key = "sett_head", .labs = &.{ "General", "Project settings", "Applies to all branches" } },
.{ .key = "brnc_side", .labs = &.{"Branches"} }, .{ .key = "brnc_head", .labs = &.{ "Branches", "All branches" } }, .{ .key = "brnc_dtal", .labs = &.{ "Branch overview", "Compute" } }, .{ .key = "brnc_newz", .labs = &.{"New branch"} }, .{ .key = "brnc_name", .labs = &.{ "Branch name", "Name" } }, .{ .key = "brnc_save", .labs = &.{"Create branch"} }, .{ .key = "brnc_done", .labs = &.{ "Branch created", "is ready" } }, .{ .key = "brnc_dele", .labs = &.{"Delete branch"} }, .{ .key = "brnc_rest", .labs = &.{ "Reset from parent", "Reset branch" } }, .{ .key = "rest_dial", .labs = &.{ "Reset branch", "Restore branch" } },
.{ .key = "pgdb_side", .labs = &.{"Postgres database"} }, .{ .key = "back_side", .labs = &.{"Backup & Restore"} }, .{ .key = "back_head", .labs = &.{ "Backup & Restore", "Backups" } }, .{ .key = "rest_butt", .labs = &.{"Restore"} },
.{ .key = "data_side", .labs = &.{"Databases"} }, .{ .key = "data_head", .labs = &.{ "Databases", "Your databases" } }, .{ .key = "data_newz", .labs = &.{"New database"} }, .{ .key = "data_name", .labs = &.{ "Database name", "Name" } }, .{ .key = "data_save", .labs = &.{"Create database"} }, .{ .key = "data_done", .labs = &.{ "Database created", "is ready" } }, .{ .key = "data_dele", .labs = &.{"Delete database"} },
.{ .key = "role_side", .labs = &.{"Roles"} }, .{ .key = "role_head", .labs = &.{ "Roles", "Your roles" } }, .{ .key = "role_newz", .labs = &.{"New role"} }, .{ .key = "role_name", .labs = &.{ "Role name", "Name" } }, .{ .key = "role_dial", .labs = &.{ "Create role", "New role" } }, .{ .key = "role_dele", .labs = &.{"Delete role"} }, .{ .key = "role_pass", .labs = &.{ "Reset password", "Reset role password" } }, .{ .key = "pass_dial", .labs = &.{ "Reset password", "shown once" } },
.{ .key = "comp_side", .labs = &.{"Computes"} }, .{ .key = "comp_head", .labs = &.{ "Computes", "Compute size" } }, .{ .key = "comp_edit", .labs = &.{ "Edit compute", "Edit" } }, .{ .key = "comp_dial", .labs = &.{ "Edit compute", "Autosuspend" } },
.{ .key = "tabl_side", .labs = &.{"Tables"} }, .{ .key = "tabl_head", .labs = &.{ "Tables", "Table list" } }, .{ .key = "sqle_side", .labs = &.{"SQL Editor"} }, .{ .key = "sqle_head", .labs = &.{ "SQL Editor", "Run query" } },
.{ .key = "moni_side", .labs = &.{"Monitoring"} }, .{ .key = "moni_head", .labs = &.{ "Monitoring", "Metrics" } }, .{ .key = "inte_side", .labs = &.{"Integrations"} }, .{ .key = "inte_head", .labs = &.{ "Integrations", "Available integrations" } },
.{ .key = "conn_butt", .labs = &.{"Connect"} }, .{ .key = "conn_dial", .labs = &.{ "Connect to your database", "Connection string" } },
.{ .key = "netw_tabz", .labs = &.{"Networking"} }, .{ .key = "netw_head", .labs = &.{ "IP Allow", "Networking" } }, .{ .key = "ipal_newz", .labs = &.{ "Add IP address", "Add IP" } }, .{ .key = "ipal_dial", .labs = &.{ "Allowed IPs", "IP address or range" } },
.{ .key = "shar_tabz", .labs = &.{"Sharing"} }, .{ .key = "shar_head", .labs = &.{ "Sharing", "Shared with" } } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
