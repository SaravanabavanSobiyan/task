#!/usr/bin/env bash
# Usage: restore.sh backups/FILE.dump
# Restores into a throwaway database, deletes it, restores again, verifies both.
set -euo pipefail
cd "$(dirname "$0")/.."
file="${1:?usage: restore.sh backups/FILE.dump}"
[[ -s "$file" && -s "$file.meta" ]] || { echo "backup or .meta missing" >&2; exit 1; }
name="do01-restore-$$"
trap 'docker rm -fv "$name" >/dev/null 2>&1 || true' EXIT
docker run -d --name "$name" --network none -e POSTGRES_PASSWORD=disposable postgres:17-alpine >/dev/null
for i in $(seq 30); do
  docker exec "$name" pg_isready -h 127.0.0.1 -U postgres >/dev/null 2>&1 && break
  [[ $i == 30 ]] && { echo "restore database not ready" >&2; exit 1; }
  sleep 1
done
SQL="SELECT count(*), md5(string_agg(id || ':' || name, ',' ORDER BY id)) FROM records"
expected=$(cat "$file.meta")
for round in first after-delete; do
  docker exec "$name" createdb -U postgres drill
  docker exec -i "$name" pg_restore -U postgres -d drill --no-owner --no-privileges --exit-on-error < "$file"
  actual=$(docker exec "$name" psql -At -U postgres -d drill -c "$SQL")
  result=FAIL; [[ "$actual" == "$expected" ]] && result=PASS
  echo "$(date -u +%FT%TZ) file=$file round=$round expected=$expected actual=$actual result=$result" | tee -a backups/restore.log
  [[ $result == PASS ]] || exit 1
  docker exec "$name" dropdb -U postgres drill
done
