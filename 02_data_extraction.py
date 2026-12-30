
import getpass
import pandas as pd

from sqlalchemy import create_engine
from sqlalchemy.engine import URL
from pathlib import Path


# ============================================================
# DATABASE CONFIGURATION
# ============================================================

DB_USER = "postgres"
DB_HOST = "localhost"
DB_PORT = 5432
DB_NAME = "CUSTOMER_INTELLIGENCE_DB"

DB_PASSWORD = getpass.getpass("Enter PostgreSQL password: ")

DATABASE_URL = URL.create(
    drivername="postgresql+psycopg2",
    username=DB_USER,
    password=DB_PASSWORD,
    host=DB_HOST,
    port=DB_PORT,
    database=DB_NAME
)

engine = create_engine(DATABASE_URL)


# ============================================================
# OUTPUT DIRECTORY
# ============================================================

output_folder = Path(
    r"C:\Users\Vaibhav\OneDrive\Desktop\AI_Powered_Analytics"
    r"\28_AI_Powered_Data_Intelligence\Practical"
    r"\02_AI_Customer_Intelligence_Retention"
    r"\data\raw"
)

output_folder.mkdir(parents=True, exist_ok=True)


# ============================================================
# DATA EXTRACTION
# ============================================================

tables = [
    "customers",
    "products",
    "orders",
    "order_items",
    "customer_interactions",
    "marketing_campaigns"
]

try:

    for table in tables:

        query = f"SELECT * FROM {table}"

        df = pd.read_sql(query, engine)

        file_path = output_folder / f"{table}.csv"

        df.to_csv(file_path, index=False)

        print(f"{table}.csv exported successfully!")
        print("Rows:", len(df))
        print("-" * 40)

    print("All customer intelligence datasets exported successfully!")

except Exception as error:

    print("Data extraction failed!")
    print("Error:", error)

finally:

    engine.dispose()
