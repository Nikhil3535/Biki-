from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_ready_success(monkeypatch):
    monkeypatch.delenv("DEMO_FAIL", raising=False)

    response = client.get("/ready")

    assert response.status_code == 200
    assert response.json()["ready"] is True


def test_ready_failure(monkeypatch):
    monkeypatch.setenv("DEMO_FAIL", "1")

    response = client.get("/ready")

    assert response.status_code == 503
    assert response.json()["ready"] is False
