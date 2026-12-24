import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.main import app


def test_homepage():
    client = app.test_client()
    response = client.get("/")

    assert response.status_code == 200
    assert response.json["application"] == "AegisCloud"
    assert response.json["version"] == "1.0.0"


def test_health():
    client = app.test_client()
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json["status"] == "healthy"


def test_readiness():
    client = app.test_client()
    response = client.get("/ready")

    assert response.status_code == 200
    assert response.json["status"] == "ready"


def test_api_status():
    client = app.test_client()
    response = client.get("/api/status")

    assert response.status_code == 200
    assert response.json["status"] == "operational"


def test_metrics():
    client = app.test_client()
    response = client.get("/metrics")

    assert response.status_code == 200
    assert b"app_requests_total" in response.data
