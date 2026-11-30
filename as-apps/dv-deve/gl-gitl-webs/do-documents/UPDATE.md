# Updates

## 2026-11-29
Added: first release of `gl-gitl-webs` (0.1.0): 129 jobs for account, settings, access, projects, repo, issues, merge requests, CI/CD, releases, wiki, snippets, data, money and help.
Added: job classes A (auto), G (needs `--force`), H (you click the last button); `jobs` shows class and proof level.
Added: plain-word mode (`gl-gitl-webs ask "show issues of acme/demo"`), `gaps`, `verify <job> fixture|live`, `alive`.
Added: project path through `--group` or `proj_name_main`.
Changed: an unknown key in `aa-conf-main.json` now stops the program (exit 2).
Added: routines `daily-check` and `weekly-look`; windows and Linux builds.
Not yet: no label was checked on the real GitLab site. Run `map` and `gaps` first.
Built (ReleaseSafe, `dist-dev`): windows-x86_64 3,051,520 bytes, sha256 5df68fb9ccf1fc3d…; linux-x86_64 13,301,624 bytes, sha256 0ae360465f81c3ae… (Linux: built, not run).
