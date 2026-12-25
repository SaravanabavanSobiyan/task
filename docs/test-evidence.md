# Test evidence

| ID | Preconditions | Action | Expected | Actual | Result |
|---|---|---|---|---|---|
| AC-01 | fresh clone | isolated Compose project `do01-final`, `PROXY_PORT=8081`; `make up`; `curl 127.0.0.1:8081/records`; `docker compose ps` | 10 records; db has no host port | Ready returned 200 on v1, 10 seeded records; db host port bindings were empty. | PASS |
| AC-02 | v1 healthy, extra record added | `make deploy VERSION=v2`; `make rollback` | v2 FAILED, v1 SUCCESS, record still present | v2 failed unhealthy (Make exit 2); rollback returned v1; all 11 records and `rollback-persistence-check` remained. | PASS |
| AC-03 | stack running | `make backup`; `make restore FILE=...` (deletes drill DB, restores again) | same count and checksum, PASS twice | Backup count/checksum `11|50cb1a67ccfebf820118dd179e60a720`; both restore rounds matched and logged PASS. | PASS |
| AC-04 | repo on GitHub | push an intentional failing test on `demo/gate-failure`; inspect Actions | gate fails, image job skipped; no passwords in logs | [Actions run 4](https://github.com/SaravanabavanSobiyan/task/actions/runs/51804693758): pytest failed, secrets job passed, image job skipped. `make logs` contained no sample credentials. Temporary test file was removed from the demo branch after the run. | PASS (gate blocked as expected) |
| UT-01 | dev dependencies installed | `make test`; `python -m ruff check .`; `docker compose -p do01-final --env-file .env config -q` | 4 passed; lint and Compose config valid | `make test`: 4 passed, 1 Starlette deprecation warning (exit 0; 0.67s). Ruff and Compose config passed. [Main CI run 1](https://github.com/SaravanabavanSobiyan/task/actions/runs/51800078190) passed quality, dependency, secret, and image scans. | PASS |
