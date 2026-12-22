#!/bin/sh
# The newest NetSeti news issue whose signature checks with news-key.pem becomes feed.json (+ feed.json.sig) here.
# An older issue, or a file without the right signature, changes nothing: the app and the program check the
# signature themselves too, so this copy needs no trust. Run in the folder of the site (GitHub runs it every half hour).
set -u
PY=${PY:-python3}
SITES=${SITES:-"https://netseti.com https://netseti.net https://bezseti.com"}

issued() {
  "$PY" -c 'import json, sys
f = json.load(open(sys.argv[1], encoding="utf-8"))
assert f.get("format") == "netseti-feed-2"
print(int(f["issued"]))' "$1" 2>/dev/null || echo -1
}

have=$(issued feed.json)
best=$have
for site in $SITES; do
  rm -f got.json got.sig got.der
  curl -fsSL --max-time 60 --max-filesize 2000000 -o got.json "$site/feed.json" || continue
  curl -fsSL --max-time 30 --max-filesize 4096 -o got.sig "$site/feed.json.sig" || continue
  base64 -d got.sig > got.der 2>/dev/null || continue
  if ! openssl dgst -sha256 -verify news-key.pem -signature got.der got.json > /dev/null 2>&1; then
    echo "$site: not signed by NetSeti"
    continue
  fi
  n=$(issued got.json)
  echo "$site: issue $n"
  if [ "$n" -gt "$best" ]; then
    best=$n
    mv got.json new.json
    mv got.sig new.sig
  fi
done
rm -f got.json got.sig got.der
if [ "$best" -gt "$have" ]; then
  mv new.json feed.json
  mv new.sig feed.json.sig
  echo "kept issue $best"
else
  rm -f new.json new.sig
  echo "no newer issue (have $have)"
fi
