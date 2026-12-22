
import pandas as pd
from pathlib import Path

PROCESSED_PATH = Path(__file__).resolve().parents[1] / Path("data/processed")

# Load all cleaned datasets
orders = pd.read_csv(PROCESSED_PATH / "cleaned_orders.csv")
customers = pd.read_csv(PROCESSED_PATH / "cleaned_customers.csv")
products = pd.read_csv(PROCESSED_PATH / "cleaned_products.csv")
items = pd.read_csv(PROCESSED_PATH / "cleaned_order_items.csv")
payments = pd.read_csv(PROCESSED_PATH / "cleaned_payments.csv")
reviews = pd.read_csv(PROCESSED_PATH / "cleaned_reviews.csv")
sellers = pd.read_csv(PROCESSED_PATH / "cleaned_sellers.csv")
categories = pd.read_csv(PROCESSED_PATH / "cleaned_categories.csv")
geo = pd.read_csv(PROCESSED_PATH / "cleaned_geolocation.csv")

results = []


# Function to record validation results
def check_result(check_name, invalid_count):

    invalid_count = int(invalid_count)

    status = "PASS" if invalid_count == 0 else "FAIL"

    results.append({
        "validation": check_name,
        "invalid_records": invalid_count,
        "status": status
    })

    print(f"{check_name}: {invalid_count} - {status}")


# 1. PRIMARY KEY VALIDATION

print("\nPRIMARY KEY VALIDATION")
print("-" * 50)

primary_keys = [
    ("Orders", orders, ["order_id"]),
    ("Customers", customers, ["customer_id"]),
    ("Products", products, ["product_id"]),
    ("Sellers", sellers, ["seller_id"]),
    ("Categories", categories, ["product_category_name"]),
    ("Order items", items, ["order_id", "order_item_id"]),
    ("Payments", payments, ["order_id", "payment_sequential"])
]

for name, df, columns in primary_keys:

    check_result(
        f"{name} duplicate keys",
        df.duplicated(subset=columns).sum()
    )

    check_result(
        f"{name} missing keys",
        df[columns].isnull().any(axis=1).sum()
    )


# 2. FOREIGN KEY VALIDATION

print("\nFOREIGN KEY VALIDATION")
print("-" * 50)

check_result(
    "Orders with invalid customer IDs",
    (~orders["customer_id"].isin(
        customers["customer_id"]
    )).sum()
)

check_result(
    "Items with invalid order IDs",
    (~items["order_id"].isin(
        orders["order_id"]
    )).sum()
)

check_result(
    "Items with invalid product IDs",
    (~items["product_id"].isin(
        products["product_id"]
    )).sum()
)

check_result(
    "Items with invalid seller IDs",
    (~items["seller_id"].isin(
        sellers["seller_id"]
    )).sum()
)

check_result(
    "Payments with invalid order IDs",
    (~payments["order_id"].isin(
        orders["order_id"]
    )).sum()
)

check_result(
    "Reviews with invalid order IDs",
    (~reviews["order_id"].isin(
        orders["order_id"]
    )).sum()
)


# 3. NUMERIC VALIDATION

print("\nNUMERIC VALIDATION")
print("-" * 50)

check_result(
    "Negative product prices",
    (items["price"] < 0).sum()
)

check_result(
    "Negative freight values",
    (items["freight_value"] < 0).sum()
)

check_result(
    "Negative payment values",
    (payments["payment_value"] < 0).sum()
)

check_result(
    "Invalid review scores",
    (~reviews["review_score"].isin([1, 2, 3, 4, 5])).sum()
)

check_result(
    "Negative delivery duration",
    (orders["delivery_days"] < 0).sum()
)

check_result(
    "Invalid geographical coordinates",
    (~(
        geo["geolocation_lat"].between(-90, 90)
        & geo["geolocation_lng"].between(-180, 180)
    )).sum()
)


# 4. MISSING VALUES REPORT

print("\nMISSING VALUES REPORT")
print("-" * 50)

datasets = {
    "orders": orders,
    "customers": customers,
    "products": products,
    "order_items": items,
    "payments": payments,
    "reviews": reviews,
    "sellers": sellers,
    "categories": categories,
    "geolocation": geo
}

missing_records = []

for name, df in datasets.items():

    print(f"\nDataset: {name}")
    print("Total rows:", len(df))
    print("Missing values:", df.isnull().sum().sum())

    for column in df.columns:

        missing_records.append({
            "dataset": name,
            "column": column,
            "missing_count": df[column].isnull().sum(),
            "missing_percentage": round(
                df[column].isnull().mean() * 100, 2
            )
        })


# 5. SAVE VALIDATION REPORTS

check_result("Missing buyer identities", customers.customer_unique_id.isna().sum())
check_result("Missing purchase dates", orders.order_purchase_timestamp.isna().sum())
check_result("Missing item amounts", items[["price", "freight_value"]].isna().sum().sum())
check_result("Missing payment values", payments.payment_value.isna().sum())
check_result("Delivered without items", (~orders.loc[orders.order_status.eq("delivered"), "order_id"].isin(items.order_id)).sum())
validation_report = pd.DataFrame(results)

validation_report.to_csv(
    PROCESSED_PATH / "data_validation_report.csv",
    index=False
)

missing_report = pd.DataFrame(missing_records)

missing_report.to_csv(
    PROCESSED_PATH / "missing_values_report.csv",
    index=False
)


# 6. FINAL SUMMARY

print("\nVALIDATION SUMMARY")
print("=" * 50)

print("Total checks:", len(validation_report))

print("Passed checks:",
      (validation_report["status"] == "PASS").sum())

print("Failed checks:",
      (validation_report["status"] == "FAIL").sum())

print("\nFailed validation details:")

print(
    validation_report[
        validation_report["status"] == "FAIL"
    ]
)

print("\nValidation reports saved successfully!")

if validation_report.status.eq("FAIL").any():
    raise ValueError("Data integrity check failed")
