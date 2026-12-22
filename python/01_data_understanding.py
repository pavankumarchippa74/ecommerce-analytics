
import pandas as pd
from pathlib import Path

# 1. Set the dataset folder path
DATA_PATH = Path(__file__).resolve().parents[1] / Path("data/raw")

# 2. Check whether the folder exists
if not DATA_PATH.exists():
    raise FileNotFoundError("Dataset folder not found!")

# 3. Get all CSV files
csv_files = list(DATA_PATH.glob("*.csv"))

print("Total CSV files found:", len(csv_files))

# 4. Display dataset names and file sizes
for file in csv_files:
    size_mb = file.stat().st_size / (1024 * 1024)

    print(f"{file.name} - {size_mb:.2f} MB")

# 5. Load the orders dataset
orders = pd.read_csv(DATA_PATH / "olist_orders_dataset.csv")

# 6. Display basic information
print("\nFIRST 5 ORDERS")
print(orders.head())

print("\nDATASET SHAPE")
print(orders.shape)

print("\nCOLUMN NAMES")
print(orders.columns.tolist())

print("\nDATA TYPES")
print(orders.dtypes)

print("\nMISSING VALUES")
print(orders.isnull().sum())

print("\nDUPLICATE ROWS")
print(orders.duplicated().sum())
