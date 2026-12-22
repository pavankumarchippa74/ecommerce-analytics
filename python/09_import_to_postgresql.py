
import pandas as pd
from pathlib import Path
from sqlalchemy import text, Numeric, create_engine

engine = create_engine("postgresql+psycopg2://")
DATA_PATH = Path(__file__).resolve().parents[1] / "data/processed"


# CSV files and corresponding SQL tables
datasets = {
    "cleaned_customers.csv": "customers",
    "cleaned_categories.csv": "categories",
    "cleaned_products.csv": "products",
    "cleaned_sellers.csv": "sellers",
    "cleaned_orders.csv": "orders",
    "cleaned_order_items.csv": "order_items",
    "cleaned_payments.csv": "payments",
    "cleaned_reviews.csv": "reviews",
    "cleaned_geolocation.csv": "geolocation"
}

# Date columns
date_columns = {
    "orders": [
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date"
    ],
    "order_items": [
        "shipping_limit_date"
    ],
    "reviews": [
        "review_creation_date",
        "review_answer_timestamp"
    ]
}

print("\nSTARTING DATA IMPORT")
print("=" * 50)

with engine.begin() as connection:

    for filename, table_name in datasets.items():

        print(f"\nImporting {table_name}...")

        df = pd.read_csv(DATA_PATH / filename)

        # Convert date columns
        for column in date_columns.get(table_name, []):

            df[column] = pd.to_datetime(
                df[column],
                errors="raise"
            )

        # Create table and insert data
        df.to_sql(
            name=table_name,
            con=connection,
            schema="public",
            if_exists="fail",
            index=False,
            chunksize=1000,
            dtype={k: Numeric(14, 2) for k in ("price", "freight_value", "payment_value") if k in df}
        )

        # Verify row count
        result = connection.execute(
            text(f"SELECT COUNT(*) FROM public.{table_name}")
        )

        row_count = result.scalar()

        if row_count != len(df):
            raise ValueError(
                f"Row count mismatch in {table_name}"
            )

        print(f"CSV rows: {len(df):,}")
        print(f"Database rows: {row_count:,}")
        print("Status: SUCCESS")

engine.dispose()

print("\n" + "=" * 50)
print("ALL DATASETS IMPORTED SUCCESSFULLY!")
print("Total tables created: 9")
