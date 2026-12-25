# Test evidence

| ID | Preconditions | Action | Expected | Actual | Result |
|---|---|---|---|---|---|
| AC-01 | fresh clone | `make up`; `curl localhost:8080/records`; `docker compose ps` | 10 records; db has no host port | Not run: Docker Engine was unavailable; `localhost:8080` refused the connection. | BLOCKED |
| AC-02 | v1 healthy, extra record added | `make deploy VERSION=v2`; `make rollback` | v2 FAILED, v1 SUCCESS, record still present | Historical staging `releases/release.log` records v2 `FAILED reason=unhealthy`, followed by v1 `SUCCESS`. An 11-row backup was recorded, but the added record's identity was not checked here. Not replayed because Docker Engine was unavailable. | PARTIAL (historical; not replayed) |
| AC-03 | stack running | `make backup`; `make restore FILE=...` (deletes drill DB, restores again) | same count and checksum, PASS twice | Historical staging `backups/restore.log` records PASS for both rounds; expected and actual were `11|8f80367157385c464035c2ebbaeefefa`. Not replayed because Docker Engine was unavailable. | PASS (historical; not replayed) |
| AC-04 | repo on GitHub | run workflow with `simulate=secret`, then `test`; `make logs` | gate fails, image job skipped; no passwords in logs | Not run: no GitHub Actions execution was available in this environment. | BLOCKED |
| UT-01 | dev dependencies installed | `make test`; `python -m ruff check .`; `docker compose --env-file .env.example config -q` | 4 passed; lint and Compose config valid | `make test`: 4 passed, 1 Starlette deprecation warning (exit 0; 0.93s). Ruff: all checks passed (exit 0). Compose config valid (exit 0). | PASS |

Historical AC-02 and AC-03 entries refer to run logs in the staging workspace dated 2026-12-25 UTC; they were not recreated in the packaged project during this verification.
