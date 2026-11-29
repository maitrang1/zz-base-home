# How to use ad-azur-webs

Commands below use `C:\zz\ad-azur-webs.exe`. Use your own path.

## First run
1. Make your Microsoft account and your Azure DevOps organization in your normal browser. The app has no sign-up job: a person must do it.
2. Run: `C:\zz\ad-azur-webs.exe login`
3. A Chrome window opens on Azure DevOps. Sign in there: email, password, then the code or passkey. Do not use `--head`: it hides the window.
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\ad-azur-webs.exe setup`, read the risk note, then run `C:\zz\ad-azur-webs.exe setup --yes`.
6. Put your organization name in `aa-conf-main.json` as `orgz_name_main`, your main project as `proj_name_main` and one repository as `repo_main_name`. The checks below use them.

## Check the site still matches
1. Run: `C:\zz\ad-azur-webs.exe map`
2. Run: `C:\zz\ad-azur-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\ad-azur-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. Run `C:\zz\ad-azur-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\ad-azur-webs.exe verify repo-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Projects | `ad-azur-webs run proj-list --live` |
| Repositories | `ad-azur-webs run repo-list --live` |
| Pull requests | `ad-azur-webs run pr-list --title my-repo --live` |
| Work items | `ad-azur-webs run wi-list --live` |
| Pipelines | `ad-azur-webs run pipe-list --live` |
| One pipeline run | `ad-azur-webs run run-view --opt 123 --live` |
| Search | `ad-azur-webs run search-run --text "login bug" --live` |
| Your tokens and keys | `ad-azur-webs run pat-list --live` · `key-list` · `auth-list` |
| Another project | add `--group "Other Project"` to any project job |

## Create a work item
1. Preview: `C:\zz\ad-azur-webs.exe run wi-create --opt Task --desc "Fix login" --text "Steps: ..."`
2. Do it: add `--live`.
3. Comment: `C:\zz\ad-azur-webs.exe run wi-comment --opt 42 --text "Fixed in main" --live`
4. Move it: `C:\zz\ad-azur-webs.exe run wi-state --opt 42 --desc Done --live`

## Pull requests
1. Open: `C:\zz\ad-azur-webs.exe run pr-create --title my-repo --opt my-branch --desc "Add feature" --text "Why" --live`
2. Approve: `C:\zz\ad-azur-webs.exe run pr-approve --title my-repo --opt 8 --live`
3. Complete (risky): `C:\zz\ad-azur-webs.exe run pr-complete --title my-repo --opt 8 --live --force`

## Projects and repositories
1. Project: `C:\zz\ad-azur-webs.exe run proj-create --title demo --opt Private --desc "my test" --live`
2. Repository: `C:\zz\ad-azur-webs.exe run repo-create --title my-repo --live`
`--opt` must be `Private` or `Public`: the app makes you choose.

## Pipelines (risky)
`C:\zz\ad-azur-webs.exe run pipe-run --opt 3 --live --force` starts pipeline 3. A pipeline may deploy, so it needs `--force`. Cancel: `run run-cancel --opt 123 --live --force`.

## Keys and tokens
1. Add an SSH key: `C:\zz\ad-azur-webs.exe run key-add --title laptop --text "ssh-rsa AAAA..." --live`
2. Make a token (risky): `C:\zz\ad-azur-webs.exe run pat-create --title my-token --live --force`. The window shows the token once. Copy it yourself: the app never reads or saves it.

## Do a risky act
Rename, change visibility, complete or abandon a pull request, run or cancel a pipeline, add or remove people, revoke a token: add `--force`.
1. Preview: `C:\zz\ad-azur-webs.exe run proj-visibility --opt Public`
2. Do it: `C:\zz\ad-azur-webs.exe run proj-visibility --opt Public --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `org-create` | Pick the name and region, finish the check |
| `org-delete` | Type the name, click delete |
| `proj-delete` | Type the name, click delete |
| `repo-drop` | Type the name, click delete |
| `plan-buy` | Pick the Azure subscription, pay |
| `pipe-new` | Pick the repo and the file |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Save each login under its own name: `printf 'name\nPASS\n' | ad-azur-webs secret --acct other`, then `ad-azur-webs secret list`. Add `--acct other` to any command. Never use this to get around limits.

## Run a routine
1. List: `C:\zz\ad-azur-webs.exe jobs`
2. Plan: `C:\zz\ad-azur-webs.exe plan access-check`
3. Approve: `C:\zz\ad-azur-webs.exe approve all`
4. Run: `C:\zz\ad-azur-webs.exe flow run access-check --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\ad-azur-webs.exe alive --live` looks at Azure DevOps and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Microsoft account and the organization by hand. Read the terms on automation.
2. `login`, then `setup --yes`.
3. Fill `orgz_name_main`, `proj_name_main` and `repo_main_name`.
4. Run `map` and `snap` on the real site. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch project.
7. Turn on the hub jobs `ad-watc` and `ad-doct` when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `ad-azur-webs status` |
| Pause everything | `ad-azur-webs pause` (then `ad-azur-webs resume`) |
| Support folder | `ad-azur-webs report` |
| Backup | `ad-azur-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill job: run `ad-azur-webs secret`. |
| no consent on file | Run `ad-azur-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `ad-azur-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | Fill `orgz_name_main` and `proj_name_main`; the repo is one name; numbers are digits; run `ad-azur-webs help`. |
| stopped by Azure DevOps | Finish the check, code or MFA in the window, then run again. |
| stopped for safety (TF400733) | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
