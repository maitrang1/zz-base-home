# What changed

## 2026-12-15 (pick)
Added: `pick --part id` names the best car to publish next. It goes down pd-prod-data's rank list and skips a car that is unsure, was sent lately, has blank form fields or has too few photos on disk. It only prints, and posts nothing. `mpla --cars ... --code <car code>` saves the car code in the ledger, so `pick` can tell which cars went out. The ledger gets a `code` column on its next live open (old rows stay blank).

## 2026-12-14 (cars)
Added: `mpla --cars file` lists a car on the vehicle form; `--rehearse` fills the form and publishes nothing. Tested on a fake page only.

## 2026-12-14
Added: first version. Post to your profile, groups, a page or Marketplace, with a preview, no double posts, and fixing of unsure posts.
