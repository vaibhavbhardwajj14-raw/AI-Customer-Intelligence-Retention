
import pandas as pd
from pathlib import Path


# ============================================================
# PROJECT: AI-POWERED CUSTOMER INTELLIGENCE
# FILE: 04_customer_analysis.py
# ============================================================

# Load cleaned datasets
data_folder = Path("data/processed")
reports_folder = Path("reports")

reports_folder.mkdir(parents=True, exist_ok=True)

customers = pd.read_csv(data_folder / "cleaned_customers.csv")
orders = pd.read_csv(data_folder / "cleaned_orders.csv")
order_items = pd.read_csv(data_folder / "cleaned_order_items.csv")

# Convert dates
orders["order_date"] = pd.to_datetime(orders["order_date"])

# Keep delivered orders only
delivered_orders = orders[
    orders["order_status"] == "Delivered"
]

# Merge datasets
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
# 01. OVERALL CUSTOMER KPIs
# ============================================================

total_customers = customers["customer_id"].nunique()

purchasing_customers = sales_data["customer_id"].nunique()

total_orders = sales_data["order_id"].nunique()

total_revenue = sales_data["net_revenue"].sum()

average_order_value = total_revenue / total_orders if total_orders else 0

print("\n========== CUSTOMER BUSINESS KPIs ==========")

print("Registered Customers:", total_customers)
print("Purchasing Customers:", purchasing_customers)
print("Delivered Orders:", total_orders)
print("Total Revenue: ₹", round(total_revenue, 2))
print("Average Order Value: ₹", round(average_order_value, 2))


# ============================================================
# 02. CUSTOMER-WISE REVENUE
# ============================================================

customer_revenue = (
    sales_data
    .groupby(["customer_id", "customer_name"], as_index=False)
    .agg(
        total_orders=("order_id", "nunique"),
        total_units=("quantity", "sum"),
        total_revenue=("net_revenue", "sum")
    )
)

customer_revenue["total_revenue"] = (
    customer_revenue["total_revenue"].round(2)
)

customer_revenue = customer_revenue.sort_values(
    "total_revenue",
    ascending=False
)

print("\n========== TOP 10 CUSTOMERS ==========")
print(customer_revenue.head(10).to_string(index=False))


# ============================================================
# 03. REPEAT VS ONE-TIME CUSTOMERS
# ============================================================

customer_frequency = (
    delivered_orders
    .groupby("customer_id")["order_id"]
    .nunique()
    .reset_index(name="total_orders")
)

repeat_customers = (
    customer_frequency["total_orders"] > 1
).sum()

one_time_customers = (
    customer_frequency["total_orders"] == 1
).sum()

print("\n========== CUSTOMER PURCHASE FREQUENCY ==========")

print("Repeat Customers:", repeat_customers)
print("One-Time Customers:", one_time_customers)


# ============================================================
# 04. CUSTOMER SEGMENT REVENUE
# ============================================================

segment_revenue = (
    sales_data
    .groupby("customer_segment", as_index=False)
    .agg(
        total_customers=("customer_id", "nunique"),
        total_revenue=("net_revenue", "sum"),
        total_orders=("order_id", "nunique")
    )
)

segment_revenue["total_revenue"] = (
    segment_revenue["total_revenue"].round(2)
)

print("\n========== CUSTOMER SEGMENT PERFORMANCE ==========")
print(segment_revenue.to_string(index=False))


# ============================================================
# 05. EXPORT CUSTOMER ANALYSIS
# ============================================================

customer_revenue.to_csv(
    reports_folder / "customer_revenue_analysis.csv",
    index=False
)

segment_revenue.to_csv(
    reports_folder / "customer_segment_analysis.csv",
    index=False
)

print("\nCustomer analysis completed successfully!")
print("Reports exported to reports folder.")
