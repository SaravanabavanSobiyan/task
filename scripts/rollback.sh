#!/usr/bin/env bash
# Restores the last healthy image. Never touches volumes.
set -euo pipefail
cd "$(dirname "$0")/.."
# after a failed deploy: go back to current. otherwise: go to previous.
if [[ -f .state/failed ]]; then file=.state/current; else file=.state/previous; fi
[[ -s "$file" ]] || { echo "No healthy version to roll back to" >&2; exit 1; }
exec bash scripts/deploy.sh "$(cat "$file")"
