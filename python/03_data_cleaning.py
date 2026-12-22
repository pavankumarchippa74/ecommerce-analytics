
import pandas as pd
from pathlib import Path

# Set folder paths
RAW_PATH = Path(__file__).resolve().parents[1] / Path("data/raw")
PROCESSED_PATH = Path(__file__).resolve().parents[1] / Path("data/processed")

# Create processed folder if it does not exist
PROCESSED_PATH.mkdir(parents=True, exist_ok=True)

# Load orders dataset
orders = pd.read_csv(
    RAW_PATH / "olist_orders_dataset.csv"
)

print("Original shape:", orders.shape)

# Remove completely duplicate rows
orders = orders.drop_duplicates()

# Check duplicate order IDs
print("Duplicate order IDs:",
      orders["order_id"].duplicated().sum())

# Convert date columns into datetime format
date_columns = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date"
]

for column in date_columns:
    orders[column] = pd.to_datetime(
        orders[column], errors="raise"
    )

# Create purchase year column
orders["purchase_year"] = (
    orders["order_purchase_timestamp"].dt.year
)

# Create purchase month column
orders["purchase_month"] = (
    orders["order_purchase_timestamp"].dt.month
)

# Create purchase day column
orders["purchase_day"] = (
    orders["order_purchase_timestamp"].dt.day_name()
)

# Calculate delivery duration in days
orders["delivery_days"] = (
    orders["order_delivered_customer_date"]
    - orders["order_purchase_timestamp"]
).dt.total_seconds() / 86400

orders["delivery_days"] = orders["delivery_days"].round(2)

# Classify delivery status
orders["delivery_status"] = "Not Delivered"

delivered = (
    (orders["order_status"] == "delivered")
    & orders["order_delivered_customer_date"].notna()
)

orders.loc[
    (orders["order_status"] == "delivered")
    & orders["order_delivered_customer_date"].isna(),
    "delivery_status"
] = "Unknown"

orders.loc[delivered, "delivery_status"] = "Unknown"

orders.loc[
    delivered &
    (orders["order_delivered_customer_date"].dt.normalize()
     <= orders["order_estimated_delivery_date"].dt.normalize()),
    "delivery_status"
] = "On Time"

orders.loc[
    delivered &
    (orders["order_delivered_customer_date"].dt.normalize()
     > orders["order_estimated_delivery_date"].dt.normalize()),
    "delivery_status"
] = "Late"

# Save cleaned dataset
orders.to_csv(
    PROCESSED_PATH / "cleaned_orders.csv",
    index=False
)

print("\nCleaned shape:", orders.shape)

print("\nDELIVERY STATUS")
print(orders["delivery_status"].value_counts())

print("\nFIRST 5 ROWS")
print(orders.head())

print("\nOrders dataset cleaned successfully!")
