import json
import logging
import os

import psycopg
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

VERSION = os.getenv("APP_VERSION", "dev")
log = logging.getLogger("api")
handler = logging.StreamHandler()
handler.setFormatter(logging.Formatter("%(message)s"))
log.addHandler(handler)
log.setLevel(logging.INFO)

app = FastAPI()


def event(name, **fields):
    log.info(json.dumps({"event": name, "version": VERSION, **fields}))


def connect():
    return psycopg.connect(
        host=os.getenv("DB_HOST", "db"),
        dbname=os.getenv("DB_NAME", "appdb"),
        user=os.getenv("DB_USER", "appuser"),
        password=os.getenv("DB_PASSWORD", ""),
        connect_timeout=3,
    )


def check_db():
    with connect() as conn:
        conn.execute("SELECT 1 FROM records LIMIT 1")


class Record(BaseModel):
    name: str = Field(min_length=1, max_length=100)


@app.get("/health/live")
def live():
    return {"status": "alive", "version": VERSION}


@app.get("/health/ready")
def ready():
    if os.getenv("BREAK_READY") == "1":
        event("not_ready", reason="simulated_failure")
        raise HTTPException(503, "not ready")
    try:
        check_db()
    except psycopg.Error as exc:
        event("not_ready", reason=type(exc).__name__)
        raise HTTPException(503, "not ready") from None
    return {"status": "ready", "version": VERSION}


@app.get("/records")
def list_records():
    with connect() as conn:
        rows = conn.execute("SELECT id, name FROM records ORDER BY id").fetchall()
    return [{"id": r[0], "name": r[1]} for r in rows]


@app.post("/records", status_code=201)
def add_record(record: Record):
    with connect() as conn:
        row = conn.execute(
            "INSERT INTO records (name) VALUES (%s) RETURNING id", (record.name,)
        ).fetchone()
    event("record_created", id=row[0])
    return {"id": row[0], "name": record.name}
