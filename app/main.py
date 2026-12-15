import os
from fastapi import FastAPI, HTTPException

APP_VERSION = os.getenv("APP_VERSION", "1.0.0")
ENVIRONMENT = os.getenv("ENVIRONMENT", "development")

app = FastAPI(
    title="CloudShop API",
    description="E-commerce API deployed using AWS ECS Fargate",
    version=APP_VERSION
)

products = [
    {
        "id": 1,
        "name": "Laptop",
        "price": 55000
    },
    {
        "id": 2,
        "name": "Keyboard",
        "price": 1500
    },
    {
        "id": 3,
        "name": "Mouse",
        "price": 800
    },
    {
        "id": 4,
        "name": "Monitor",
        "price": 12000
    }
]


@app.get("/")
def home():
    return {
        "message": "Welcome to CloudShop API",
        "version": APP_VERSION,
        "environment": ENVIRONMENT
    }


@app.get("/health")
def health():
    return {
        "status": "healthy"
    }


@app.get("/version")
def version():
    return {
        "version": APP_VERSION,
        "environment": ENVIRONMENT
    }


@app.get("/products")
def get_products():
    return {
        "total": len(products),
        "products": products
    }


@app.get("/products/{product_id}")
def get_product(product_id: int):
    for product in products:
        if product["id"] == product_id:
            return product

    raise HTTPException(
        status_code=404,
        detail="Product not found"
    )