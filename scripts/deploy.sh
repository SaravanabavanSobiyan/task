#!/usr/bin/env bash
# Usage: deploy.sh VERSION
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${1:-}"
TIMEOUT="${TIMEOUT:-60}"
mkdir -p .state releases

record() { echo "$(date -u +%FT%TZ) version=$VERSION result=$1" | tee -a releases/release.log; }
fail() { record "FAILED reason=$1"; exit 1; }

# 1. validate configuration
[[ "$VERSION" =~ ^[A-Za-z0-9._-]+$ && "$VERSION" != latest ]] || fail invalid_version
[[ -f .env ]] || fail missing_env
for key in POSTGRES_DB POSTGRES_USER POSTGRES_PASSWORD APP_DB_PASSWORD; do
  grep -q "^$key=." .env || fail "missing_$key"
done
docker image inspect "do01-app:$VERSION" >/dev/null 2>&1 || fail image_not_found
export APP_VERSION="$VERSION"
docker compose config -q || fail invalid_compose

# 2. deploy and wait for readiness
touch .state/failed
docker compose up -d --wait --wait-timeout "$TIMEOUT" || fail unhealthy

# 3. smoke test through the proxy
port=$(grep '^PROXY_PORT=' .env | cut -d= -f2 || true)
url="http://127.0.0.1:${port:-8080}"
body=$(curl -fsS --retry 5 --retry-delay 2 --retry-all-errors "$url/health/ready") || fail smoke_ready
grep -q "\"version\":\"$VERSION\"" <<<"$body" || fail wrong_version
curl -fsS "$url/records" >/dev/null || fail smoke_records

# 4. record the healthy version
current=$(cat .state/current 2>/dev/null || true)
if [[ -n "$current" && "$current" != "$VERSION" ]]; then echo "$current" > .state/previous; fi
echo "$VERSION" > .state/current
rm .state/failed
record SUCCESS
