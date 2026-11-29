# How to use gl-gitl-webs

Commands below use `C:\zz\gl-gitl-webs.exe`. Use your own path. `acme/demo` stands for your project path.

## First run (one tiny step at a time)
1. Create your GitLab account by hand at gitlab.com (captcha and email link are yours). Skip if you have one.
2. Run: `C:\zz\gl-gitl-webs.exe login`
3. Sign in by hand in the window that opens (username or email, password, 2FA). The terminal prints `logged in`.
4. Turn on real runs: `C:\zz\gl-gitl-webs.exe setup`, read the risk note, then `C:\zz\gl-gitl-webs.exe setup --yes`.
5. Set your default project in `aa-conf-main.json`: `"proj_name_main": "acme/demo"`.
6. Check the buttons match: `C:\zz\gl-gitl-webs.exe map`, then `C:\zz\gl-gitl-webs.exe gaps`.
7. Set GitLab to English once: `C:\zz\gl-gitl-webs.exe run lang-set --opt English --live`.

## Optional: let it fill the sign-in form
Save your login first (`printf 'you@example.com\nyour-password\n' | C:\zz\gl-gitl-webs.exe secret`). Then `run login --live` fills the form. 2FA stays yours.

## Several accounts
Not used: one account only (`acct_maxx_coun` 1).

## Look at your work
| Want | Command |
|---|---|
| Your projects | `gl-gitl-webs run proj-list --live` |
| Issues of a project | `gl-gitl-webs run issue-list --group acme/demo --live` |
| Merge requests | `gl-gitl-webs run mr-list --group acme/demo --live` |
| Pipelines | `gl-gitl-webs run pipe-list --group acme/demo --live` |
| Your to-dos | `gl-gitl-webs run todo-list --live` |
| In plain words | `gl-gitl-webs ask "show issues of acme/demo" --live` |

## Make and change things
| Want | Command |
|---|---|
| New issue | `gl-gitl-webs run issue-create --title "Bug" --desc "It breaks" --live` |
| Comment | `gl-gitl-webs run issue-comment --title "Bug" --text "Fixed" --live` |
| New branch | `gl-gitl-webs run branch-create --title feat-x --opt main --live` |
| New merge request | `gl-gitl-webs run mr-create --opt feat-x --title "Add x" --live` |
| Merge (needs OK) | `gl-gitl-webs run mr-merge --title "Add x" --live --force` |
| Run a pipeline (needs OK) | `gl-gitl-webs run pipe-run --opt main --live --force` |
| New project | `gl-gitl-webs run proj-create --title my-app --live` |
| Star | `gl-gitl-webs run proj-star --group acme/demo --live` |

## Tokens, keys, people
| Want | Command |
|---|---|
| New token (needs OK; you copy the value) | `gl-gitl-webs run pat-create --title ci --opt read_api --date 2027-01-01 --live --force` |
| Revoke a token | `gl-gitl-webs run pat-revoke --title ci --live --force` |
| Add an SSH key | `gl-gitl-webs run ssh-add --title laptop --text "ssh-ed25519 AAAA..." --live --force` |
| Invite a person | `gl-gitl-webs run member-add --to bob --opt Developer --live --force` |

## Jobs where the last click is yours
Class H jobs (`jobs` shows `H`) open the form and stop. You press the final button. They are: delete project, group or account, add a card, buy a plan, cancel a plan, start a trial, add a CI variable (you type the value).
1. Run: `gl-gitl-webs run proj-drop --group acme/demo --live --force`
2. Look at the window. Check the name. Click Delete yourself.

## Use it every day
1. See every job and its class: `gl-gitl-webs jobs`. A = automatic, G = needs `--force`, H = you click.
2. Plan a routine: `gl-gitl-webs plan daily-check`; approve once: `gl-gitl-webs approve all`; run: `gl-gitl-webs flow run daily-check --live`.
3. Check you are still signed in: `gl-gitl-webs alive`.
4. See proof for a job: `gl-gitl-webs verify proj-list fixture`, `gl-gitl-webs verify proj-list live`.

## What is proven
Every job runs on a fake GitLab in the tests ("mock"). No label has been checked on the real site yet. Run `map` and `gaps` first. A job gets a live proof after one real run you did by hand.

## If something stops
| Message | Fix |
|---|---|
| `needs you: solve the captcha` / `enter your 2FA code` | Do it in the window. It continues by itself. |
| `needs you: log in by hand` | Run `gl-gitl-webs login`. |
| `page changed` (exit 3) | GitLab changed a button. Run `doctor`, then put the new name in `labl_over`. |
| `blocked` (exit 4) | A limit, quiet hours or a missing OK. Read the line; add `--force` only for risky jobs you want. |
| `stopped to keep your account safe` | GitLab warned or limited you. It rests 24 hours. Check GitLab, then `gl-gitl-webs resume`. |
| `bad usage` | A flag is missing. Run `gl-gitl-webs jobs` and read the hint of the job. |
