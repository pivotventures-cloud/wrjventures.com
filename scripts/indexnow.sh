#!/bin/bash
# Tell Bing (and the other IndexNow engines: Yandex, Naver, Seznam, Yep) that pages changed,
# so they re-read them in minutes instead of whenever they next crawl. ChatGPT search leans on Bing.
#
# Run AFTER a push is live (GitHub Pages takes ~1-2 min):
#   scripts/indexnow.sh                                    # every URL in sitemap.xml + llms.txt
#   scripts/indexnow.sh https://wrjventures.com/snappaint/ # just the pages you changed
#
# The key is public by design: it is served at https://wrjventures.com/1cdd3ae68056b5f888d07c6fbcbab654.txt
# and only proves we own the site. Don't delete or rename that file.
set -euo pipefail
cd "$(dirname "$0")/.."
KEY="1cdd3ae68056b5f888d07c6fbcbab654"

if [ $# -gt 0 ]; then urls=("$@")
else
  urls=($(grep -o '<loc>[^<]*' sitemap.xml | sed 's/<loc>//'))
  urls+=("https://wrjventures.com/llms.txt")
fi

json=$(printf '"%s",' "${urls[@]}"); json="[${json%,}]"
code=$(curl -s -o /dev/null -w '%{http_code}' -X POST https://api.indexnow.org/indexnow \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d "{\"host\":\"wrjventures.com\",\"key\":\"$KEY\",\"keyLocation\":\"https://wrjventures.com/$KEY.txt\",\"urlList\":$json}")
echo "IndexNow: sent ${#urls[@]} URL(s), HTTP $code (200 or 202 = accepted)"
[ "$code" = 200 ] || [ "$code" = 202 ]
