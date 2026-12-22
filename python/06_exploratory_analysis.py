
import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path

DATA_PATH = Path(__file__).resolve().parents[1] / Path("data/processed")
REPORT_PATH = Path(__file__).resolve().parents[1] / Path("reports")

REPORT_PATH.mkdir(parents=True, exist_ok=True)

# Load cleaned datasets
orders = pd.read_csv(DATA_PATH / "cleaned_orders.csv")
customers = pd.read_csv(DATA_PATH / "cleaned_customers.csv")
items = pd.read_csv(DATA_PATH / "cleaned_order_items.csv")
products = pd.read_csv(DATA_PATH / "cleaned_products.csv")
payments = pd.read_csv(DATA_PATH / "cleaned_payments.csv")
reviews = pd.read_csv(DATA_PATH / "cleaned_reviews.csv")

orders["order_purchase_timestamp"] = pd.to_datetime(
    orders["order_purchase_timestamp"]
)

# Select delivered orders
delivered = orders[
    orders["order_status"] == "delivered"
].copy()

# Select items belonging to delivered orders
sales = items[
    items["order_id"].isin(delivered["order_id"])
].copy()


# 1. KEY PERFORMANCE INDICATORS

total_revenue = sales["price"].sum()

total_orders = orders["order_id"].nunique()

delivered_orders = delivered["order_id"].nunique()

customer_data = delivered.merge(
    customers,
    on="customer_id",
    how="left", validate="many_to_one"
)

total_customers = customer_data[
    "customer_unique_id"
].nunique()

average_order_value = total_revenue / delivered_orders

print("\nKEY PERFORMANCE INDICATORS")
print("=" * 50)

print(f"Total Revenue: R$ {total_revenue:,.2f}")
print(f"Total Orders: {total_orders:,}")
print(f"Delivered Orders: {delivered_orders:,}")
print(f"Unique Purchasing Customers: {total_customers:,}")
print(f"Average Order Value: R$ {average_order_value:,.2f}")


# 2. MONTHLY SALES ANALYSIS

sales_data = sales.merge(
    delivered[["order_id", "order_purchase_timestamp"]],
    on="order_id",
    how="left", validate="many_to_one"
)

sales_data["month"] = (
    sales_data["order_purchase_timestamp"]
    .dt.to_period("M")
    .astype(str)
)

monthly_sales = (
    sales_data.groupby("month")["price"]
    .sum().round(2)
    .sort_index()
)

plt.figure(figsize=(14, 6))

monthly_sales.plot(
    kind="line",
    marker="o",
    color="royalblue"
)

plt.title("Monthly Sales Revenue")
plt.xlabel("Month")
plt.ylabel("Revenue (BRL)")
plt.xticks(rotation=45)
plt.grid(alpha=0.3)
plt.tight_layout()

plt.savefig(
    REPORT_PATH / "monthly_sales.png",
    dpi=300
)

plt.close()


# 3. TOP 10 PRODUCT CATEGORIES

product_sales = sales.merge(
    products[
        ["product_id", "product_category_name_english"]
    ],
    on="product_id",
    how="left", validate="many_to_one"
)

top_categories = (
    product_sales.groupby(
        "product_category_name_english"
    )["price"]
    .sum()
    .nlargest(10).round(2)
)

plt.figure(figsize=(12, 6))

top_categories.sort_values().plot(
    kind="barh",
    color="seagreen"
)

plt.title("Top 10 Product Categories by Revenue")
plt.xlabel("Revenue (BRL)")
plt.ylabel("Product Category")
plt.tight_layout()

plt.savefig(
    REPORT_PATH / "top_categories.png",
    dpi=300
)

plt.close()


# 4. PAYMENT METHOD ANALYSIS

delivered_payments = payments[
    payments["order_id"].isin(delivered["order_id"])
]

payment_methods = (
    delivered_payments.groupby("payment_type")["payment_value"]
    .sum().round(2).sort_values(ascending=False)
)

plt.figure(figsize=(9, 6))

payment_methods.plot(
    kind="bar",
    color="orange"
)

plt.title("Delivered payments by method")
plt.xlabel("Payment Method")
plt.ylabel("Payment value (BRL)")
plt.xticks(rotation=30)
plt.tight_layout()

plt.savefig(
    REPORT_PATH / "payment_methods.png",
    dpi=300
)

plt.close()


# 5. CUSTOMER SATISFACTION

review_distribution = (
    reviews["review_score"]
    .value_counts()
    .sort_index()
)

average_rating = reviews["review_score"].mean()

print(f"\nAverage Review Score: {average_rating:.2f}/5")

plt.figure(figsize=(8, 5))

review_distribution.plot(
    kind="bar",
    color="mediumpurple"
)

plt.title("Customer Review Distribution")
plt.xlabel("Review Score")
plt.ylabel("Number of Reviews")
plt.xticks(rotation=0)
plt.tight_layout()

plt.savefig(
    REPORT_PATH / "customer_reviews.png",
    dpi=300
)

plt.close()


# 6. DELIVERY PERFORMANCE

delivery_performance = (
    delivered["delivery_status"].value_counts()
)

known_deliveries = delivered[
    delivered["delivery_status"].isin(
        ["On Time", "Late"]
    )
]

on_time_percentage = (
    known_deliveries["delivery_status"]
    .eq("On Time")
    .mean() * 100
)

print("\nDELIVERY PERFORMANCE")
print(delivery_performance)

print(f"On-Time Delivery Rate: {on_time_percentage:.2f}%")

print(
    f"Average Delivery Days: "
    f"{delivered['delivery_days'].mean():.2f}"
)

plt.figure(figsize=(8, 6))

delivery_performance.plot(
    kind="pie",
    autopct="%1.1f%%",
    startangle=90
)

plt.title("Delivery Performance")
plt.ylabel("")
plt.tight_layout()

plt.savefig(
    REPORT_PATH / "delivery_performance.png",
    dpi=300
)

plt.close()


# 7. SAVE ANALYSIS REPORTS

monthly_sales.to_csv(
    REPORT_PATH / "monthly_sales.csv"
)

top_categories.to_csv(
    REPORT_PATH / "top_categories.csv"
)

payment_methods.to_csv(
    REPORT_PATH / "payment_methods.csv"
)

review_distribution.to_csv(
    REPORT_PATH / "review_distribution.csv"
)

delivery_performance.to_csv(
    REPORT_PATH / "delivery_performance.csv"
)

print("\nEXPLORATORY DATA ANALYSIS COMPLETED!")
print("All charts and reports saved successfully.")
