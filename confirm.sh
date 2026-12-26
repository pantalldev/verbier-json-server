#!/bin/bash
# Triggers each reported bug directly, to show whether an image really has it. Separate from Verbier's test.
set -euo pipefail
image=$1
id=$(docker run -d -p 127.0.0.1:0:3000 "$image"); trap 'docker rm -f "$id" >/dev/null' EXIT
base="http://$(docker port "$id" 3000 | head -1)"
curl -s --retry 20 --retry-all-errors --retry-delay 1 -o /dev/null "$base/db"
json='content-type: application/json'
curl -s -o /dev/null -X POST -H "$json" -d '{"id":2,"draft":false}' "$base/posts"
echo "$image"
echo "  396 id after an edit:         $(curl -s -X PATCH -H "$json" -d '{"title":"edited"}' "$base/posts/1" | jq -c .id)"
echo "  412 items with draft=false:   $(curl -s "$base/posts?draft=false" | jq length)"
echo "  411 two form posts in a row:  $(for i in 1 2; do curl -s -o /dev/null -w '%{http_code} ' -d title=new "$base/posts"; done)"
