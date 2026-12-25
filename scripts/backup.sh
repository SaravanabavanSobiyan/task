#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
mkdir -p backups
file="backups/appdb-$(date -u +%Y%m%dT%H%M%SZ).dump"
SQL="SELECT count(*), md5(string_agg(id || ':' || name, ',' ORDER BY id)) FROM records"
docker compose exec -T db sh -c 'pg_dump -Fc -U "$POSTGRES_USER" "$POSTGRES_DB"' > "$file.tmp"
docker compose exec -T db sh -c 'psql -At -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "$1"' _ "$SQL" > "$file.meta"
mv "$file.tmp" "$file"
echo "backup=$file count|checksum=$(cat "$file.meta")"
