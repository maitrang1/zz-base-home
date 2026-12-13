# CONFIG

## Program
| | |
|---|---|
| File | `pn-part-dire.exe` (Windows) · `pn-part-dire` (Linux, macOS) |
| Run | `pn-part-dire <command> [flags]` · `pn-part-dire help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\da-data\pn-part-dire` | any path |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/da-data/pn-part-dire` | any path, `~` ok |
| trsh_dirz_wind | Trash folder on Windows: where the old private file of a revived partner is moved (the one `zz-dele-auto` of the repo) | `E:\zz-base-home\zz-dele-auto` | any path |
| trsh_dirz_unix | Trash folder on Linux and macOS | `~/zz-base-home/zz-dele-auto` | any path, `~` ok |
| busy_msec | How long to wait for another run | 5000 | 100 to 600000 |
| sqli_sync_dire | How hard the partner list is saved | FULL | NORMAL, FULL, EXTRA |
| sqli_sync_file | How hard each partner file is saved | NORMAL | NORMAL, FULL, EXTRA |
| prov_enab | Make a private file for each new partner | true | true, false |
| impo_batc_rows | Rows saved together in an import | 1000 | 1 to 100000 |
| impo_rows_maxz | Most rows in one import | 2000000 | 1 and up |
| impo_errs_maxz | Most refused rows listed | 10000 | 1 and up |
| impo_file_maxz | Biggest import file, in bytes | 536870912 | 1 and up |
| meta_byte_maxz | Biggest extra-data text per partner | 8192 | 2 to 1048576 |
| name_byte_maxz | Longest name, in bytes | 200 | 1 to 4096 |
| keyz_retr_maxz | Tries to find a free internal number | 8 | 1 to 100 |
| list_rows_dflt | Partners shown by `list` | 50 | 1 up to the max below |
| list_rows_maxz | Most partners per `list` | 1000 | 1 and up |
| fold_size_maxz | Most entries per folder level: files in a `c` folder, `c` folders in a `b` folder, `b` folders in an `a` folder. A full one makes the next partner start the next. Room in total: this number to the 4th power | 1000 | 1 to 1000 |
| logz_byte_maxz | Longest single diary or backlog entry, in bytes (how many entries there are is never limited) | 65536 | 1 to 1048576 |
| fiel_list | Extra-data keys a partner may have, with the type of each value | the built-in list below | an object of `key: type`; a key is 4-letter words joined by `_`; a type is `text` `inte` `real` `bool` `date` `list` `obje` |

## Input
- Email, full_name, phon (international, like `+84901234567`; spaces and dashes are dropped; `--phon ""` clears it), host and `meta` (a small JSON object) on the command line. Every `meta` key must be on the field list (below); anything else is refused.
- Import files: `.csv` (header row with `mail`, and optionally `full_name`, `phon`, `meta`, `host`) or `.jsonl` (one JSON object per line with the same names). One row per line.

## Output
Lines on screen. With `--json`: one document with `ok`, `cmd`, `exit`, and for writes `dry_run`. A refusal adds `code` and `msg`.


## Extra-data keys
The built-in list, used when `fiel_list` is not set. A key outside the list, or a value of the wrong type, is refused (exit 2). Setting `null` on any key removes it. Types: `text` a string · `inte` a whole number · `real` any number · `bool` true or false · `date` `YYYY-MM-DD` · `list` a JSON list · `obje` a JSON object.
| Group | Keys |
|---|---|
| Identity | kind · lega_name · trad_name · disp_name · alia_list · sour_name · dupe_keyz |
| Legal | lega_form · regi_ctry · regi_numb · taxz_iden · vatz_iden · leiz_iden · duns_iden · foun_date (date) · indu_code · size_band · webs_urlz |
| Person | firs_name · midd_name · last_name · nick_name · birt_date (date) · gend · titl · salu · role · empl_iden · lang · phot_urlz · docu_numb |
| Address | addr_regi · addr_bill · addr_ship (all obje) |
| Contact | chat_iden · soci_urlz (list) · pref_chan · pers_list (list) |
| Hierarchy | pare_iden · root_iden · repo_iden · chil_list · bran_list · memb_list · owne_list (lists) |
| Roles | role_list (list) · tier · cate · ownr_iden |
| Finance | bank_ibaz · bank_swif · curr · payt_term · payt_meth · taxz_stat · cred_limi (real) · comm_rate (real) · with_rate (real) |
| Contract | agre_iden · slaz · terr · star_date · stop_date · rene_date (dates) · pric_list · sign_list (lists) |
| Compliance | kycz_stat · sanc_stat · peps_stat · medi_stat · taxf_form · form_cert · insu_cert · sanc_date · insu_date · rete_date (dates) · bene_list · lice_list (lists) · risk_scor (real) · cons_flag (bool) |
| Activity | last_cont (date) · orde_coun · tick_coun (inte) · trai_stat · rati (real) · note · tags (list) · atta_list (list) |
| Work | task_next (list) · task_done (list, at most one item: the last task done) · pers_note · shor_dema (short-term demand) · long_dema (long-term demand) · buyi_stag (deal stage) · date_next (date, next follow-up) |

The work diary and the backlog are not extra-data keys: they have no size limit, so they live in the partner's private file (commands `diar` and `back`, see HOW-TO.md). If you set `fiel_list` in the settings file it replaces the built-in list, so add the Work keys to it too.

## Files
In the data folder:
| File | What it is |
|---|---|
| `data.db` | The partner list and the history |
| `a000/b000/c000/<id>.db` | One private file per partner. The folders are numbered (`aNNN/bNNN/cNNN`, filled in order, `fold_size_maxz` per level). It holds the partner's work diary and backlog: entries are only added, never changed or removed |
| `part.lock` | Present while a write runs |
| `import-<id>.ckpt` | Where a saved import stopped |
| `import-<id>.errs.txt` | Rows the last import refused |
