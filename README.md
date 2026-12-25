# Reliable Container Deployment and Recovery (DO-01)
Nginx proxy, FastAPI app, PostgreSQL. Local staging with Docker Compose.

## Requirements
Docker with Compose v2, make, bash, curl. Python 3.12 for tests.
On Windows, run these commands from Git Bash with Docker Desktop's Linux engine running.

## Quick start
    make up
    curl localhost:8080/health/ready
    curl localhost:8080/records        # 10 seeded records

`make up` creates `.env` from `.env.example` (sample credentials, local use only).

## Commands
| Command | Purpose |
|---|---|
| `make up` | build v1 and broken v2, deploy |
| `make test` | unit tests (first: `pip install --require-hashes -r requirements.txt -r requirements-dev.txt`) |
| `make deploy VERSION=v2` | deploy a version (v2 is intentionally broken) |
| `make rollback` | restore last healthy image |
| `make backup` / `make restore FILE=backups/x.dump` | backup and restore drill |
| `make down` | stop, keep data |

Reset the demo (DESTROYS DATA): `docker compose down -v && rm -rf .state releases backups`
`make build` never overwrites a tag. To rebuild locally: `docker rmi do01-app:v1 do01-app:v2`.

## Configuration
| Variable | Meaning |
|---|---|
| APP_VERSION | image tag |
| PROXY_PORT | host port (127.0.0.1 only), default 8080 |
| POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD | database and admin account |
| APP_DB_PASSWORD | password of least-privilege `appuser` |

Ports: proxy 80 (host 8080), app 8000 and db 5432 internal only.
Routes: `/health/live`, `/health/ready`, `GET/POST /records`.

## Versions
Python packages are pinned with hashes in `requirements*.txt`. Images: python:3.12-slim, nginx:1.28-alpine, postgres:17-alpine.

## Assumptions
Single host, one operator, synthetic data only.

## Known limitations
- Base images are pinned by tag, not yet by digest.
- A failed deploy causes downtime until `make rollback` is run (manual).
- No TLS locally. No automatic alerting.
- Backups are local, unencrypted and unscheduled. Avoid writes during backup (checksum is taken separately).
- Database schema migrations are not handled.
- Local deploy uses locally built images, not the GHCR images from CI.
- GitHub Actions passed on `main`; the intentionally failing-test gate was demonstrated on `demo/gate-failure`.
- `docs/demo-script.md` is a recording outline; no demo video is included.

## AI assistance
Code and documents were drafted with Claude (Anthropic). I reviewed and verified them as recorded in `docs/test-evidence.md`.
