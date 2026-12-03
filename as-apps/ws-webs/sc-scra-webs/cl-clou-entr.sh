#!/bin/sh
# Cloud Run job wrapper: pull the db from the bucket, run sc-scra-webs, push the db back
D=/home/scra/.zz-base-home-tena/as-apps/ws-webs/sc-scra
B=/mnt/db
F=scra-inde.db
mkdir -p "$D"
[ -f "$B/$F" ] && cp "$B/$F" "$D/$F"
/app/sc-scra-webs "$@"
RC=$?
[ -f "$D/$F-wal" ] && echo "warn: $F-wal left behind, db copy may miss rows" >&2
[ -f "$D/$F" ] && cp "$D/$F" "$B/$F"
exit $RC
