
import pandas as pd
from pathlib import Path

RAW_PATH = Path(__file__).resolve().parents[1] / Path("data/raw")
PROCESSED_PATH = Path(__file__).resolve().parents[1] / Path("data/processed")

PROCESSED_PATH.mkdir(parents=True, exist_ok=True)


# Function to save cleaned datasets
def save_dataset(df, filename):
    df.to_csv(PROCESSED_PATH / filename, index=False)
    print(filename, "saved successfully")
    print("Shape:", df.shape)
    print("-" * 50)


# 1. CUSTOMERS DATASET

customers = pd.read_csv(
    RAW_PATH / "olist_customers_dataset.csv"
)

customers = customers.drop_duplicates()

customers["customer_city"] = (
    customers["customer_city"].str.strip().str.title()
)

customers["customer_state"] = (
    customers["customer_state"].str.strip().str.upper()
)

save_dataset(customers, "cleaned_customers.csv")


# 2. CATEGORY TRANSLATION DATASET

categories = pd.read_csv(
    RAW_PATH / "product_category_name_translation.csv"
)

categories = categories.drop_duplicates()

categories["product_category_name"] = (
    categories["product_category_name"].str.strip()
)

categories["product_category_name_english"] = (
    categories["product_category_name_english"].str.strip()
)

save_dataset(categories, "cleaned_categories.csv")


# 3. PRODUCTS DATASET

products = pd.read_csv(
    RAW_PATH / "olist_products_dataset.csv"
)

products = products.drop_duplicates()

products = products.merge(
    categories,
    on="product_category_name",
    how="left",
    validate="many_to_one"
)

products["product_category_name"] = (
    products["product_category_name"].fillna("unknown")
)

products["product_category_name_english"] = (
    products["product_category_name_english"].fillna("unknown")
)

save_dataset(products, "cleaned_products.csv")


# 4. ORDER ITEMS DATASET

items = pd.read_csv(
    RAW_PATH / "olist_order_items_dataset.csv"
)

items = items.drop_duplicates()

items["shipping_limit_date"] = pd.to_datetime(
    items["shipping_limit_date"],
    errors="raise"
)

# Calculate item price including freight
items["total_item_value"] = (
    items["price"] + items["freight_value"]
).round(2)

print("Negative item prices:",
      (items["price"] < 0).sum())

print("Negative freight values:",
      (items["freight_value"] < 0).sum())

save_dataset(items, "cleaned_order_items.csv")


# 5. PAYMENTS DATASET

payments = pd.read_csv(
    RAW_PATH / "olist_order_payments_dataset.csv"
)

payments = payments.drop_duplicates()

payments["payment_type"] = (
    payments["payment_type"].str.strip().str.lower()
)

print("Negative payment values:",
      (payments["payment_value"] < 0).sum())

save_dataset(payments, "cleaned_payments.csv")


# 6. REVIEWS DATASET

reviews = pd.read_csv(
    RAW_PATH / "olist_order_reviews_dataset.csv"
)

reviews = reviews.drop_duplicates()

reviews["review_creation_date"] = pd.to_datetime(
    reviews["review_creation_date"],
    errors="raise"
)

reviews["review_answer_timestamp"] = pd.to_datetime(
    reviews["review_answer_timestamp"],
    errors="raise"
)

# Validate review scores
invalid_scores = ~reviews["review_score"].between(1, 5)

print("Invalid review scores:", invalid_scores.sum())

# Classify customer satisfaction
reviews["review_category"] = "Unknown"

reviews.loc[
    reviews["review_score"].between(1, 2),
    "review_category"
] = "Negative"

reviews.loc[
    reviews["review_score"] == 3,
    "review_category"
] = "Neutral"

reviews.loc[
    reviews["review_score"].between(4, 5),
    "review_category"
] = "Positive"

save_dataset(reviews, "cleaned_reviews.csv")


# 7. SELLERS DATASET

sellers = pd.read_csv(
    RAW_PATH / "olist_sellers_dataset.csv"
)

sellers = sellers.drop_duplicates()

sellers["seller_city"] = (
    sellers["seller_city"].str.strip().str.title()
)

sellers["seller_state"] = (
    sellers["seller_state"].str.strip().str.upper()
)

save_dataset(sellers, "cleaned_sellers.csv")


# 8. GEOLOCATION DATASET

geo = pd.read_csv(
    RAW_PATH / "olist_geolocation_dataset.csv"
)

geo = geo.drop_duplicates()

geo["geolocation_city"] = (
    geo["geolocation_city"].str.strip().str.title()
)

geo["geolocation_state"] = (
    geo["geolocation_state"].str.strip().str.upper()
)

# Validate latitude and longitude
valid_coordinates = (
    geo["geolocation_lat"].between(-90, 90)
    & geo["geolocation_lng"].between(-180, 180)
)

print("Invalid coordinates:",
      (~valid_coordinates).sum())

geo = geo[valid_coordinates].drop_duplicates()

save_dataset(geo, "cleaned_geolocation.csv")


print("\nALL REMAINING DATASETS CLEANED SUCCESSFULLY!")
