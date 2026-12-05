# CONFIG: da-loca-clou

## Program
File `aa-conf-main.json` in the app folder (found up to 2 folders above the exe). Missing file = defaults. An unknown key stops the program. Run `E:\zz-base-home\as-apps\da-data\da-loca-clou\zig-out\bin\da-loca-clou.exe help` for commands. Built with Zig 0.17.0.

## Settings
| name | does | default | allowed |
|---|---|---|---|
| secr_loca_main | vault folder: key, logins | `~/.zz-base-secr/as-apps/da-data/da-loca-clou` | any path |
| srcs_list | folders to send: name, Windows path, Linux path | one entry `zalo` (the reader's outbox) | list; name 1 to 20 letters without `/ \ . :` or space |
| vend_pick_main | cloud service | `gdri` | `gdri` (Google Drive), `oned` (OneDrive), `drop` (Dropbox) |
| gdri_clie_idzz / oned_clie_idzz / drop_clie_idzz | your client id for that service | empty | text |
| gdri_apiz_urlz, gdri_auth_urlz, gdri_toke_urlz | Google addresses | the official ones | https, no trailing slash |
| gdri_fold_namz | top folder in your Drive | `zz-base-home` | text without `/ \ ' "` |
| oned_apiz_urlz, oned_auth_urlz, oned_toke_urlz | Microsoft addresses | the official ones | https, no trailing slash |
| drop_apiz_urlz, drop_cont_urlz, drop_auth_urlz, drop_toke_urlz | Dropbox addresses | the official ones | https, no trailing slash |
| auth_open_mode | open the sign-in page in your browser | true | true, false (false = only print the link) |
| auth_port_main | fixed sign-in port, 0 = random (Dropbox uses 53682 when 0) | 0 | 0 or 1024 and up |
| auth_wait_secs | how long `auth` waits for you | 300 | 1 and up |
| segm_maxx_byte | biggest file it will send | 3145728 | 1024 to 4000000 |
| sync_batc_maxz | most files per run | 50 | 1 to 1000 |
| quot_stop_perc | stop when the cloud is this full | 95 | 50 to 100 |
| retr_coun_maxz | tries per call for busy or down answers | 3 | 1 to 9 |
| retr_back_msec | first wait before a retry (doubles) | 1000 | 100 and up |
| time_secs | most seconds one call may take | 60 | 1 and up |
| rand_seed_fixd | test only | 0 | must be 0 |

## Input
Files `<yyyymm>-t<12 letters>-<6 digits>.ndj` in each source folder.

## Output
In your cloud: `<app>/<yyyy>/<mm>/<thread>-<seq>-<hash8>.seg` inside the top folder. On your PC: sent files move to the `sent` folder beside the outbox. Exit codes 0 ok · 1 failed · 2 usage · 3 finding · 4 blocked.

## Files
Vault folder: `cr-keyz-main.bin` (your key), `au-toke-gdri.json` / `au-toke-oned.json` / `au-toke-drop.json` (your logins), `sk-clie-<service>-secr.txt` (client secret, only if the service asks for one).
