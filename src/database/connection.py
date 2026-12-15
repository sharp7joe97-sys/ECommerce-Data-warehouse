
import os

from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

load_dotenv()


def get_engine():

    database_url = URL.create(
        drivername="postgresql+psycopg2",
        username=os.getenv("POSTGRES_USER"),
        password=os.getenv("POSTGRES_PASSWORD"),
        host=os.getenv("POSTGRES_HOST"),
        port=int(os.getenv("POSTGRES_PORT", "5432")),
        database=os.getenv("POSTGRES_DB")
    )

    engine = create_engine(
        database_url,
        pool_pre_ping=True
    )

    return engine


def test_connection():

    engine = get_engine()

    with engine.connect() as connection:

        result = connection.execute(
            text("SELECT current_database(), version()")
        )

        database, version = result.fetchone()

        print("Database connection successful!")
        print(f"Database: {database}")
        print(f"PostgreSQL version: {version}")

    engine.dispose()


if __name__ == "__main__":
    test_connection()
