# What changed

## 2026-12-15 (cars, 0.4.0)
Changed: `pick` is gone. `cars --part id` takes the best-ranked ready car from pd-prod-data and previews it. With `--rehearse` it saves the car's files and fills the form; with `--live` it posts, and saves the car code in the ledger by itself. It skips a car that is unsure, was sent lately or has blank form lines. Settings: `pick_nich`, `pick_cool_days` and `pick_scan_maxz` are now `cars_nich`, `cars_cool_days` and `cars_scan_maxz`; `pick_phot_minz` is gone (the ready flag already checks photos). Rename them in your own config, or the app refuses to start.

## 2026-12-15 (pick)
Added: `pick --part id` names the best car to publish next. It goes down pd-prod-data's rank list and skips a car that is unsure, was sent lately, has blank form fields or has too few photos on disk. It only prints, and posts nothing. `mpla --cars ... --code <car code>` saves the car code in the ledger, so `pick` can tell which cars went out. The ledger gets a `code` column on its next live open (old rows stay blank).

## 2026-12-14 (cars)
Added: `mpla --cars file` lists a car on the vehicle form; `--rehearse` fills the form and publishes nothing. Tested on a fake page only.

## 2026-12-14
Added: first version. Post to your profile, groups, a page or Marketplace, with a preview, no double posts, and fixing of unsure posts.
