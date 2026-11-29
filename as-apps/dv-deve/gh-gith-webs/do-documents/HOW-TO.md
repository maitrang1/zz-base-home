# How to use gh-gith-webs

Commands below use `C:\zz\gh-gith-webs.exe`. Use your own path.

## First run
1. Make your GitHub account in your normal browser. The app has no sign-up job: GitHub does not allow accounts made by a program.
2. Run: `C:\zz\gh-gith-webs.exe login`
3. A Chrome window opens on GitHub. Sign in there: password, then the 2FA code or passkey. Do not use `--head`: it hides the window.
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\gh-gith-webs.exe setup`, read the risk note, then run `C:\zz\gh-gith-webs.exe setup --yes`.
6. Put your GitHub name in `aa-conf-main.json` as `user_name_main` and one repository you own as `repo_main_name` (for example `you/test-repo`). The checks below use them.

## Check the site still matches
1. Run: `C:\zz\gh-gith-webs.exe map`
2. Run: `C:\zz\gh-gith-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\gh-gith-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. Run `C:\zz\gh-gith-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\gh-gith-webs.exe verify repo-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your repositories | `gh-gith-webs run repo-list --live` |
| Notifications | `gh-gith-webs run notif-view --live` |
| Issues of a repo | `gh-gith-webs run issue-list --title you/test-repo --live` |
| Pull requests | `gh-gith-webs run pr-list --title you/test-repo --live` |
| Workflow runs | `gh-gith-webs run actions-view --title you/test-repo --live` |
| Security alerts | `gh-gith-webs run deps-view --title you/test-repo --live` |
| Search | `gh-gith-webs run search-run --text "zig http" --live` |
| Your keys, devices, apps | `gh-gith-webs run key-list --live` · `session-list` · `app-list` |

## Make a repository
1. Preview: `C:\zz\gh-gith-webs.exe run repo-create --title test-repo --opt Private --desc "my test"`
2. Do it: `C:\zz\gh-gith-webs.exe run repo-create --title test-repo --opt Private --desc "my test" --live`
`--opt` must be `Public` or `Private`. GitHub's own form starts on Public, so the app makes you choose.

## Open an issue and comment
1. `C:\zz\gh-gith-webs.exe run issue-create --title you/test-repo --desc "Bug in login" --text "Steps: ..." --live`
2. `C:\zz\gh-gith-webs.exe run issue-comment --title you/test-repo --opt 7 --text "Fixed in main" --live`
3. `C:\zz\gh-gith-webs.exe run issue-close --title you/test-repo --opt 7 --live`

## Pull requests
1. Open: `C:\zz\gh-gith-webs.exe run pr-create --title you/test-repo --opt main...my-branch --desc "Add feature" --text "Why" --live`
2. Merge (risky): `C:\zz\gh-gith-webs.exe run pr-merge --title you/test-repo --opt 8 --live --force`

## Releases
`C:\zz\gh-gith-webs.exe run release-create --title you/test-repo --opt v1.0.0 --desc "First release" --text "Notes" --live --force`

## Keys and tokens
1. Add an SSH key: `C:\zz\gh-gith-webs.exe run key-add --title laptop --text "ssh-ed25519 AAAA..." --live`
2. Make a token (risky): `C:\zz\gh-gith-webs.exe run token-create --title my-token --live --force`. The window shows the token once. Copy it yourself: the app never reads or saves it.

## Do a risky act
Rename, make public, archive, merge, publish, add people, delete a key: add `--force`.
1. Preview: `C:\zz\gh-gith-webs.exe run repo-archive --title you/test-repo`
2. Do it: `C:\zz\gh-gith-webs.exe run repo-archive --title you/test-repo --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `repo-drop` | Check the name, click the red delete button |
| `repo-transfer` | Check the new owner, click transfer |
| `account-delete` | Type your name, click delete |
| `plan-upgrade`, `payment-open` | Enter the card, click pay |
| `twofa-open` | Scan the code, type the 6 digits |
| `secret-open` | Paste the secret value |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Save each login under its own name: `printf 'name\nPASS\n' | gh-gith-webs secret --acct other`, then `gh-gith-webs secret list`. Add `--acct other` to any command. Each account has its own browser profile, database and limits. Never use this to get around limits.

## Run a routine
1. List: `C:\zz\gh-gith-webs.exe jobs`
2. Plan: `C:\zz\gh-gith-webs.exe plan access-check`
3. Approve: `C:\zz\gh-gith-webs.exe approve all`
4. Run: `C:\zz\gh-gith-webs.exe flow run access-check --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\gh-gith-webs.exe alive --live` looks at GitHub and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the GitHub account by hand.
2. `login`, then `setup --yes`.
3. Fill `user_name_main` and `repo_main_name`.
4. Run `map` and `snap` on the real site. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch repository.
7. Turn on the hub jobs `gh-watc` and `gh-doct` when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `gh-gith-webs status` |
| Pause everything | `gh-gith-webs pause` (then `gh-gith-webs resume`) |
| Support folder | `gh-gith-webs report` |
| Backup | `gh-gith-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `gh-gith-webs secret`. |
| no consent on file | Run `gh-gith-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `gh-gith-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | The repo must look like `owner/name`; numbers are digits; run `gh-gith-webs help`. |
| stopped by GitHub | Finish the captcha, code or 2FA in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
