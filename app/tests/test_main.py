from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_home():
    response = client.get("/")

    assert response.status_code == 200
    assert response.json()["message"] == "Welcome to CloudShop API"


def test_health():
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_products():
    response = client.get("/products")

    assert response.status_code == 200
    assert response.json()["total"] == 4


def test_single_product():
    response = client.get("/products/1")

    assert response.status_code == 200
    assert response.json()["name"] == "Laptop"


def test_invalid_product():
    response = client.get("/products/999")

    assert response.status_code == 404


def test_version():
    response = client.get("/version")

    assert response.status_code == 200
    assert "version" in response.json()
    assert "environment" in response.json()