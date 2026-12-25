# Architecture
```mermaid
flowchart LR
  U[Operator / browser] -->|127.0.0.1:8080| P[nginx proxy]
  subgraph frontend
    P -->|8000| A[FastAPI app, UID 10001]
  end
  subgraph backend [backend, internal]
    A -->|5432, appuser| D[(PostgreSQL)]
  end
  D --- V[volume dbdata]
```
# Security trade-offs
- Access control: only the proxy publishes a port; the API itself has no authentication (out of scope). Anyone with Docker access on the host is effectively an administrator.
- Least privilege: appuser has SELECT and INSERT on `records` only.
- Secrets: runtime secrets come from `.env` (git-ignored); they are visible via `docker inspect`. Production should use a secret manager. Build needs no secrets; CI uses the short-lived GITHUB_TOKEN only to push.
- Resource limits: proxy 128 MB / 0.5 CPU, app 256 MB / 0.5 CPU, db 512 MB / 1 CPU. Logs rotate at 10 MB x 3.
- Hardening: app is read-only, drops all capabilities, no-new-privileges. Proxy and db use image defaults.
- Production TLS: terminate at nginx on 443 with an ACME (Let's Encrypt) certificate, redirect 80 to 443, enable HSTS, never commit private keys.
