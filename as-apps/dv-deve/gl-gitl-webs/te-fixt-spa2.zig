// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Mock GitLab pages, part 2: projects, groups, repo, issues, merge requests, CI/CD, releases, wiki, data
// Flo: Spec rows (path, title, boxes, combos, buttons "label=>result text") > rendered by te-fixt-spec
// I/O: none (constants) > []Spec (project path is acme/demo; every combo also offers "o", buttons "T" "u1" stand for list rows)
// ===================================================================
const t = @import("te-fixt-type.zig"); const Spec = t.Spec;
pub const SPECS = [_]Spec{
.{ .path = "/dashboard/projects", .pre = false, .title = "Your projects Projects" },
.{ .path = "/acme/demo", .pre = false, .title = "Project information Repository", .btns = &.{ "Star=>Starred: Unstar", "Unstar=>Unstarred: Star", "Code", "Download zip=>Download started: download" } },
.{ .path = "/projects/new", .pre = false, .title = "New project", .boxes = &.{.{ .lab = "Project name" }}, .combos = &.{.{ .lab = "Visibility Level", .opts = &.{ "Private", "Public", "o" } }}, .btns = &.{ "Create blank project", "Create project=>Project created: project was created" } },
.{ .path = "/acme/demo/-/forks/new", .pre = false, .title = "Fork project", .btns = &.{"Fork project=>Forked: forked from"} },
.{ .path = "/acme/demo/-/edit", .pre = false, .title = "Edit project", .boxes = &.{ .{ .lab = "Project name" }, .{ .lab = "Description" }, .{ .lab = "Enter the project name to confirm" } }, .combos = &.{.{ .lab = "Visibility level", .opts = &.{ "Private", "Public", "o" } }}, .btns = &.{ "Save changes=>Saved: updated successfully", "Archive project", "Yes, archive=>Archived: archived", "Delete project", "Export project=>Project export started: export started" } },
.{ .path = "/dashboard/groups", .pre = false, .title = "Your groups Groups" },
.{ .path = "/groups/new", .pre = false, .title = "New group", .boxes = &.{.{ .lab = "Group name" }}, .combos = &.{.{ .lab = "Visibility Level", .opts = &.{ "Private", "Public", "o" } }}, .btns = &.{"Create group=>Group created: group was created"} },
.{ .path = "/groups/acme/demo", .pre = false, .title = "Group information Subgroups and projects" },
.{ .path = "/groups/acme/demo/-/edit", .pre = false, .title = "Edit group", .boxes = &.{.{ .lab = "Enter the group name to confirm" }}, .btns = &.{"Delete group"} },
.{ .path = "/acme/demo/-/new/main", .pre = false, .title = "New file", .boxes = &.{ .{ .lab = "File name" }, .{ .lab = "File contents" }, .{ .lab = "Commit message" } }, .btns = &.{"Commit changes=>Committed: changes have been committed"} },
.{ .path = "/acme/demo/-/commits/main", .pre = false, .title = "Commits History" },
.{ .path = "/acme/demo/-/branches", .pre = false, .title = "Active branches Branches", .btns = &.{ "T", "Delete branch", "Yes, delete=>Branch removed: deleted" } },
.{ .path = "/acme/demo/-/branches/new", .pre = false, .title = "New branch", .boxes = &.{ .{ .lab = "Branch name" }, .{ .lab = "Create from" } }, .btns = &.{"Create branch=>Branch created"} },
.{ .path = "/acme/demo/-/tags", .pre = false, .title = "Tags", .btns = &.{ "T", "Delete tag", "Yes, delete=>Tag removed: deleted" } },
.{ .path = "/acme/demo/-/tags/new", .pre = false, .title = "New tag", .boxes = &.{ .{ .lab = "Tag name" }, .{ .lab = "Create from" }, .{ .lab = "Message" } }, .btns = &.{"Create tag=>Tag created"} },
.{ .path = "/search", .pre = false, .title = "Search results", .boxes = &.{.{ .lab = "Search GitLab" }} },
.{ .path = "/acme/demo/-/issues", .pre = false, .title = "Issues Issue details Add a comment", .boxes = &.{.{ .lab = "Write a comment or drag your files here..." }}, .btns = &.{ "T", "Comment=>Commented: comment added", "Close issue=>Closed: closed this issue", "Reopen issue=>Reopened: reopened this issue", "Edit assignee", "u1=>Assigned: assigned", "Export as CSV=>CSV export started: export started" } },
.{ .path = "/acme/demo/-/issues/new", .pre = false, .title = "New issue", .boxes = &.{ .{ .lab = "Title" }, .{ .lab = "Description" } }, .btns = &.{"Create issue=>Issue created"} },
.{ .path = "/acme/demo/-/labels/new", .pre = false, .title = "New label", .boxes = &.{.{ .lab = "Title" }}, .btns = &.{"Create label=>Label was created"} },
.{ .path = "/acme/demo/-/milestones/new", .pre = false, .title = "New milestone", .boxes = &.{ .{ .lab = "Title" }, .{ .lab = "Due date" } }, .btns = &.{"Create milestone=>Milestone created"} },
.{ .path = "/acme/demo/-/boards", .pre = false, .title = "Issue boards" },
.{ .path = "/acme/demo/-/merge_requests", .pre = false, .title = "Merge requests Merge request details Overview Add a comment", .boxes = &.{.{ .lab = "Write a comment or drag your files here..." }}, .btns = &.{ "T", "Comment=>Commented: comment added", "Approve=>Approved: approved this merge request", "Merge", "Confirm merge=>Merged: merged this merge request", "Close merge request=>Closed: closed this merge request" } },
.{ .path = "/acme/demo/-/merge_requests/new", .pre = false, .title = "New merge request", .boxes = &.{ .{ .lab = "Title" }, .{ .lab = "Description" } }, .combos = &.{.{ .lab = "Source branch", .opts = &.{ "main", "o" } }}, .btns = &.{"Create merge request=>Merge request created"} },
.{ .path = "/acme/demo/-/pipelines", .pre = false, .title = "Pipelines", .btns = &.{ "T", "Retry pipeline=>Pipeline retried: retried", "Cancel pipeline", "Yes, cancel=>Pipeline canceled: canceled" } },
.{ .path = "/acme/demo/-/pipelines/new", .pre = false, .title = "New pipeline", .boxes = &.{.{ .lab = "Run for branch name or tag" }}, .btns = &.{"New pipeline=>Pipeline created"} },
.{ .path = "/acme/demo/-/jobs", .pre = false, .title = "Jobs" },
.{ .path = "/acme/demo/-/settings/ci_cd", .pre = false, .title = "CI/CD Variables Runners Available runners", .boxes = &.{.{ .lab = "Key" }}, .btns = &.{"Add variable"} },
.{ .path = "/acme/demo/-/pipeline_schedules", .pre = false, .title = "Pipeline schedules", .btns = &.{ "T", "Delete schedule", "Yes, delete=>Schedule removed: deleted" } },
.{ .path = "/acme/demo/-/pipeline_schedules/new", .pre = false, .title = "New schedule", .boxes = &.{ .{ .lab = "Description" }, .{ .lab = "Interval Pattern" } }, .btns = &.{"Create pipeline schedule=>Schedule created: schedule was created"} },
.{ .path = "/acme/demo/-/environments", .pre = false, .title = "Environments" },
.{ .path = "/acme/demo/-/packages", .pre = false, .title = "Package registry" },
.{ .path = "/acme/demo/-/container_registry", .pre = false, .title = "Container Registry" },
.{ .path = "/acme/demo/-/releases", .pre = false, .title = "Releases" },
.{ .path = "/acme/demo/-/releases/new", .pre = false, .title = "New release", .boxes = &.{ .{ .lab = "Release title" }, .{ .lab = "Release notes" } }, .combos = &.{.{ .lab = "Tag name", .opts = &.{ "v1", "o" } }}, .btns = &.{"Create release=>Release created"} },
.{ .path = "/acme/demo/-/wikis/pages", .pre = false, .title = "Wiki pages" },
.{ .path = "/acme/demo/-/wikis/new", .pre = false, .title = "New page", .boxes = &.{ .{ .lab = "Title" }, .{ .lab = "Content" } }, .btns = &.{"Create page=>Page created"} },
.{ .path = "/dashboard/snippets", .pre = false, .title = "Snippets" },
.{ .path = "/-/snippets/new", .pre = false, .title = "New snippet", .boxes = &.{ .{ .lab = "Title" }, .{ .lab = "File contents" } }, .combos = &.{.{ .lab = "Visibility Level", .opts = &.{ "Private", "o" } }}, .btns = &.{"Create snippet=>Snippet created"} },
.{ .path = "/dashboard/todos", .pre = false, .title = "To-Do List", .btns = &.{"Mark all as done=>Marked as done: marked as done"} },
.{ .path = "/dashboard/issues", .pre = false, .title = "Issues" },
.{ .path = "/dashboard/merge_requests", .pre = false, .title = "Merge requests" },
.{ .path = "/explore", .pre = false, .title = "Explore projects" },
.{ .path = "/acme/demo/-/activity", .pre = false, .title = "Project activity" },
.{ .path = "/acme/demo/-/graphs/main", .pre = false, .title = "Contributor analytics" },
.{ .path = "/groups/acme/demo/-/usage_quotas", .pre = false, .title = "Usage Quotas" },
.{ .path = "/groups/acme/demo/-/audit_events", .pre = false, .title = "Audit events" },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
