#!/bin/bash
set -euo pipefail
psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v pw="$APP_DB_PASSWORD" <<'SQL'
CREATE TABLE records (id SERIAL PRIMARY KEY, name TEXT NOT NULL);
INSERT INTO records (name) SELECT 'synthetic-record-' || g FROM generate_series(1, 10) g;
CREATE ROLE appuser LOGIN PASSWORD :'pw';
GRANT SELECT, INSERT ON records TO appuser;
GRANT USAGE ON SEQUENCE records_id_seq TO appuser;
SQL
