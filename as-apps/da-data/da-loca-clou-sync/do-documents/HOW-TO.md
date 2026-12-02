# How to use da-loca-clou-sync

Short name used here: `dacs` = `E:\zz-base-home\as-apps\da-data\da-loca-clou-sync\zig-out\bin\da-loca-clou-sync.exe`

## 1. Make your key
```
dacs key init
```
It prints a recovery code (58 letters in groups of 6). Write it on paper or print it. Keep it away from this PC.
Run it only once: a key is never overwritten.

## 2. See the code again
```
dacs key show --yes
```

## 3. Create the vendor app (once, you only)
You need a client id from the service you picked in `vend_pick_main` (default Google).
- Google: Google Cloud console → new project → APIs: turn on Google Drive API → OAuth consent screen (External, publish to "In production") → Credentials → OAuth client ID → type Desktop app. Copy the client id into `gdri_clie_idzz`. If Google also gives a client secret, put it alone in a file `clie-gdri.txt` in the vault folder (CONFIG.md, Files).
- Microsoft: Entra admin center → App registrations → account type "Personal Microsoft accounts" → Authentication → add "Mobile and desktop" with `http://localhost` → API permissions: Files.ReadWrite.AppFolder, offline_access. Copy the application id into `oned_clie_idzz`.
- Dropbox: App console → Scoped access → App folder → permissions files.content.write and files.metadata.read → redirect `http://localhost:53682/cb`. Copy the app key into `drop_clie_idzz`.
Until you publish and verify the app, other people see a "not verified" screen and only 100 people can sign in.

## 4. Sign in
```
dacs auth
```
Your browser opens. Sign in and allow access. The page says `Signed in. You can close this tab now.`
Output: `ok: signed in, login saved`
For another service add `--vend oned` or `--vend drop`.

## 5. Send
Preview first:
```
dacs sync
```
Send for real:
```
dacs sync --live
```
Output: `live: 2 seen · 2 sent · 0 already there · 0 skipped · 0 failed`
To run it every morning, turn on the chain `da-aday` in the hub.

## 6. Read your files on another device
Download the `.seg` files from your cloud folder into one folder, then:
```
dacs key restore YOURCODE-GROUPS-HERE
dacs export --from C:\Downloads\segs --to C:\Downloads\chats
```
You get one text file per chat. A second run never overwrites the first; it adds `_1`.

## 7. See where things stand
```
dacs status
dacs check
```
`check` lists what is done, skipped and still to do.

## When something goes wrong
| Message | What to do |
|---|---|
| no encryption key | run `dacs key init` (or `key restore`) |
| no client id | do step 3 |
| not signed in / login rejected | run `dacs auth` |
| storage full | free space in your cloud, or pick another service |
| sign-in not finished | run `dacs auth` again and finish the page in time |
| cannot decrypt | the key is not the one used for these files: restore the right recovery code |
| file too big | the source app made a file over `segm_maxx_byte`; it stays in the outbox |
| bad config | fix the key named in the message |
