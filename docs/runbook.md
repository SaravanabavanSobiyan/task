# Incident runbook
Preconditions: shell in the repo folder, Docker running, `.env` present.
First look: `docker compose ps` and `make logs`.

## 1. Database unavailable
Recognise: `/health/ready` returns 503 while `/health/live` is 200; log event `not_ready` with `OperationalError`.
Respond: `docker compose logs db --tail=50`, check disk (`df -h`), then `docker compose restart db`.
If data is corrupt: keep the volume, take a copy, then recover from the latest verified backup.
Success: ready returns 200 and `/records` shows the expected count.

## 2. App unhealthy
Recognise: deploy prints `FAILED reason=unhealthy`, proxy returns 502, or app is `unhealthy` in `ps`.
Respond: `docker compose logs app --tail=50`. After a release, run `make rollback`. Otherwise `docker compose restart app`.
Success: ready returns 200 with the expected version.

## 3. Disk full or backup failure
Recognise: `make backup` exits non-zero, a leftover `backups/*.tmp`, "No space left on device", `df -h` near 100%.
Respond: `docker system df`; remove unneeded images and old backups. Never run `docker volume prune` or `down -v`. Run `make backup` again, then `make restore FILE=...`.
Success: restore log shows `result=PASS`.
