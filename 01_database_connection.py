
import getpass
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

# Database configuration
DB_USER = "postgres"
DB_HOST = "localhost"
DB_PORT = 5432
DB_NAME = "CUSTOMER_INTELLIGENCE_DB"

# Secure password input
DB_PASSWORD = getpass.getpass("Enter PostgreSQL password: ")

# Safely construct database URL
DATABASE_URL = URL.create(
    drivername="postgresql+psycopg2",
    username=DB_USER,
    password=DB_PASSWORD,
    host=DB_HOST,
    port=DB_PORT,
    database=DB_NAME
)

engine = create_engine(DATABASE_URL)

try:
    with engine.connect() as connection:
        result = connection.execute(
            text("SELECT current_database();")
        )

        print("Database connected successfully!")
        print("Connected Database:", result.scalar())

except Exception as error:
    print("Database connection failed!")
    print("Error:", error)

finally:
    engine.dispose()
