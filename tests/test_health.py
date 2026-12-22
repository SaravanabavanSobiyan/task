import psycopg
from fastapi.testclient import TestClient

from app import main

client = TestClient(main.app)


def test_live():
    assert client.get("/health/live").status_code == 200


def test_ready_ok(monkeypatch):
    monkeypatch.setattr(main, "check_db", lambda: None)
    assert client.get("/health/ready").status_code == 200


def test_ready_db_down(monkeypatch):
    def fail():
        raise psycopg.OperationalError("down")

    monkeypatch.setattr(main, "check_db", fail)
    assert client.get("/health/ready").status_code == 503


def test_broken_release(monkeypatch):
    monkeypatch.setenv("BREAK_READY", "1")
    assert client.get("/health/ready").status_code == 503
