#!/usr/bin/env bash
set -euo pipefail
export IMAGE=${1:?Indiquer une image Docker}
version=${2:?Indiquer la version attendue}
docker compose pull web
docker compose up -d --wait --wait-timeout 60 web
bash scripts/test-http.sh "http://127.0.0.1:${PORT:-8080}" "$version"
