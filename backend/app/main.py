
from fastapi import FastAPI
from sqlalchemy import text

from app.database import engine

app = FastAPI(title="Aid Connect API")


@app.get("/")
def home():
    return {"message": "Aid Connect API is running!"}


@app.get("/db-test")
def test_database():
    with engine.connect() as connection:
        result = connection.execute(text("SELECT current_database()"))
        database_name = result.scalar()

    return {
        "message": "Database connection successful!",
        "database": database_name
    }
