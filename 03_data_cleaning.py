
import pandas as pd
from pathlib import Path


# ============================================================
# PROJECT: CUSTOMER INTELLIGENCE & RETENTION
# FILE: 03_data_cleaning.py
# ============================================================

# Define project directories
raw_folder = Path("data/raw")
processed_folder = Path("data/processed")

processed_folder.mkdir(parents=True, exist_ok=True)


# Dataset names
tables = [
    "customers",
    "products",
    "orders",
    "order_items",
    "customer_interactions",
    "marketing_campaigns"
]


# ============================================================
# DATA CLEANING FUNCTION
# ============================================================

def clean_dataset(table_name):

    print(f"\nCleaning {table_name}.csv")

    file_path = raw_folder / f"{table_name}.csv"

    df = pd.read_csv(file_path)

    original_rows = len(df)

    # Remove duplicate records
    df = df.drop_duplicates()

    # Clean text columns
    text_columns = df.select_dtypes(
        include=["object"]
    ).columns

    for column in text_columns:
        df[column] = df[column].str.strip()

    # Convert date columns
    date_columns = [
        column for column in df.columns
        if "date" in column.lower()
    ]

    for column in date_columns:
        df[column] = pd.to_datetime(
            df[column],
            errors="coerce"
        )

    # Dataset-specific validation
    if table_name == "customers":
        df = df.dropna(
            subset=["customer_id", "customer_name", "email"]
        )
        df = df[df["age"].between(18, 100)]

    elif table_name == "products":
        df = df.dropna(
            subset=["product_id", "product_name", "unit_price"]
        )
        df = df[df["unit_price"] >= 0]

    elif table_name == "orders":
        df = df.dropna(
            subset=["order_id", "customer_id", "order_date"]
        )

    elif table_name == "order_items":
        df = df.dropna(
            subset=["order_item_id", "order_id", "product_id"]
        )
        df = df[df["quantity"] > 0]
        df = df[df["unit_price"] >= 0]
        df = df[df["discount_pct"].between(0, 100)]

    elif table_name == "customer_interactions":
        df = df.dropna(
            subset=["interaction_id", "customer_id"]
        )
        df = df[df["satisfaction_score"].between(1, 5)]

    elif table_name == "marketing_campaigns":
        df = df.dropna(
            subset=["campaign_id", "customer_id", "campaign_date"]
        )

    # Export cleaned dataset
    output_path = processed_folder / f"cleaned_{table_name}.csv"

    df.to_csv(output_path, index=False)

    print("Original rows:", original_rows)
    print("Cleaned rows:", len(df))
    print("Duplicates removed:", original_rows - len(df))
    print("Missing values remaining:", df.isnull().sum().sum())
    print("Saved:", output_path)


# ============================================================
# CLEAN ALL DATASETS
# ============================================================

for table in tables:
    clean_dataset(table)

print("\nAll datasets cleaned successfully!")
