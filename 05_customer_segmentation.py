
import pandas as pd
from pathlib import Path


# ============================================================
# PROJECT: AI-POWERED CUSTOMER INTELLIGENCE
# FILE: 05_customer_segmentation.py
# ============================================================

data_folder = Path("data/processed")
reports_folder = Path("reports")

reports_folder.mkdir(parents=True, exist_ok=True)

# Load cleaned datasets
customers = pd.read_csv(data_folder / "cleaned_customers.csv")
orders = pd.read_csv(data_folder / "cleaned_orders.csv")
order_items = pd.read_csv(data_folder / "cleaned_order_items.csv")

orders["order_date"] = pd.to_datetime(orders["order_date"])

# Keep delivered orders
delivered_orders = orders[
    orders["order_status"] == "Delivered"
]

# Merge sales data
sales_data = (
    delivered_orders
    .merge(customers, on="customer_id", how="inner")
    .merge(order_items, on="order_id", how="inner")
)

# Calculate net revenue
sales_data["net_revenue"] = (
    sales_data["quantity"]
    * sales_data["unit_price"]
    * (1 - sales_data["discount_pct"] / 100)
)


# ============================================================
# 01. CALCULATE RFM METRICS
# ============================================================

analysis_date = pd.Timestamp("2026-12-29")

rfm = (
    sales_data
    .groupby(["customer_id", "customer_name"])
    .agg(
        last_purchase=("order_date", "max"),
        frequency=("order_id", "nunique"),
        monetary=("net_revenue", "sum")
    )
    .reset_index()
)

rfm["recency"] = (
    analysis_date - rfm["last_purchase"]
).dt.days

print("\n========== RFM METRICS ==========")
print(rfm.head(10).to_string(index=False))


# ============================================================
# 02. ASSIGN RFM SCORES
# ============================================================

rfm["R_score"] = pd.qcut(
    rfm["recency"].rank(method="first", ascending=False),
    5,
    labels=[1, 2, 3, 4, 5]
).astype(int)

rfm["F_score"] = pd.qcut(
    rfm["frequency"].rank(method="first"),
    5,
    labels=[1, 2, 3, 4, 5]
).astype(int)

rfm["M_score"] = pd.qcut(
    rfm["monetary"].rank(method="first"),
    5,
    labels=[1, 2, 3, 4, 5]
).astype(int)

rfm["RFM_score"] = (
    rfm["R_score"]
    + rfm["F_score"]
    + rfm["M_score"]
)


# ============================================================
# 03. CUSTOMER SEGMENTATION
# ============================================================

def assign_segment(row):

    if (
        row["R_score"] >= 4
        and row["F_score"] >= 4
        and row["M_score"] >= 4
    ):
        return "Champions"

    elif (
        row["R_score"] >= 3
        and row["F_score"] >= 3
    ):
        return "Loyal Customers"

    elif (
        row["R_score"] >= 4
        and row["F_score"] <= 2
    ):
        return "Recent Customers"

    elif (
        row["R_score"] <= 2
        and row["F_score"] >= 3
    ):
        return "At Risk"

    else:
        return "Needs Attention"


rfm["customer_segment"] = rfm.apply(
    assign_segment,
    axis=1
)


# ============================================================
# 04. SEGMENT PERFORMANCE
# ============================================================

segment_summary = (
    rfm
    .groupby("customer_segment", as_index=False)
    .agg(
        total_customers=("customer_id", "count"),
        total_revenue=("monetary", "sum"),
        average_frequency=("frequency", "mean")
    )
)

segment_summary["total_revenue"] = (
    segment_summary["total_revenue"].round(2)
)

segment_summary["average_frequency"] = (
    segment_summary["average_frequency"].round(2)
)

print("\n========== CUSTOMER SEGMENT SUMMARY ==========")
print(segment_summary.to_string(index=False))


# ============================================================
# 05. EXPORT RESULTS
# ============================================================

rfm.to_csv(
    reports_folder / "customer_rfm_segmentation.csv",
    index=False
)

segment_summary.to_csv(
    reports_folder / "customer_segment_summary.csv",
    index=False
)

print("\nRFM segmentation completed successfully!")
print("Reports saved in reports folder.")
