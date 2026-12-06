# da-loca-clou

Sends your files to your own cloud folder (Google Drive, OneDrive or Dropbox), locked with your own key first. The cloud only sees scrambled files. No server of ours is involved.

## What it does
An app that writes finished files into an "outbox" folder (`za-zalo-mess` did until 2026-12-06; the shipped config has no source now) can be backed up this way. This tool locks each file with your key and uploads it into one folder of your cloud account. After the cloud confirms, the local file moves to a `sent` folder. Nothing is deleted.

## Requirements
- Windows or Linux
- A Google, Microsoft (personal) or Dropbox account
- A client id for that service (one-time setup, HOW-TO step 3)

## Quick start
1. Make your key and save the recovery code it shows:
```
E:\zz-base-home\as-apps\da-data\da-loca-clou\zig-out\bin\da-loca-clou.exe key init
```
Output: `RECOVERY CODE (write it down or print it, keep it safe):` then your code.
2. Check what would be sent (nothing is sent yet):
```
E:\zz-base-home\as-apps\da-data\da-loca-clou\zig-out\bin\da-loca-clou.exe sync
```
Output: `dry-run: 0 seen · 0 sent · 0 already there · 0 skipped · 0 failed`
3. Sign in and send for real: HOW-TO steps 3 to 5.

## Key behavior
- Files are locked on your PC before they leave it.
- Lose the key file and the recovery code and your files can never be opened again.
- It touches only its own folder in your cloud.
- It stops by itself if you are signed out, storage is full or the service is down.
- Google shows a "not verified" screen at sign-in until the app is verified. That is expected for now.

## Next
- [HOW-TO.md](HOW-TO.md) every command step by step
- [CONFIG.md](CONFIG.md) every setting
- [UPDATE.md](UPDATE.md) what changed
