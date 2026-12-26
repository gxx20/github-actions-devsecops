#!/usr/bin/env bash
set -euo pipefail
url=${1:-http://127.0.0.1:8080}
version=${2:-$(cat "$(dirname "$0")/../VERSION")}
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
request(){
  local status
  status=$(curl -sS --max-time 4 --retry 5 --retry-connrefused --retry-delay 1 -o "$tmp" -w '%{http_code}' "$url$1")
  echo "GET $1 HTTP $status (attendu $2)"
  [[ "$status" == "$2" ]]
}
request /health 200
grep -qx 'ok' "$tmp"
request / 200
grep -Fq 'État du service web' "$tmp"
grep -Fq "<dd>$version</dd>" "$tmp"
echo "Version $version confirmée"
request /absent 404
