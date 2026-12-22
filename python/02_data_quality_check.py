
import pandas as pd
from pathlib import Path

DATA_PATH = Path(__file__).resolve().parents[1] / Path("data/raw")

csv_files = sorted(DATA_PATH.glob("*.csv"))

for file in csv_files:

    df = pd.read_csv(file)

    print("\n" + "=" * 60)
    print("DATASET:", file.name)
    print("=" * 60)

    print("\nTOTAL ROWS:", df.shape[0])
    print("TOTAL COLUMNS:", df.shape[1])

    print("\nCOLUMN NAMES:")
    print(df.columns.tolist())

    print("\nDATA TYPES:")
    print(df.dtypes)

    print("\nMISSING VALUES:")
    print(df.isnull().sum())

    print("\nMISSING VALUES PERCENTAGE:")
    print((df.isnull().mean() * 100).round(2))

    print("\nDUPLICATE ROWS:")
    print(df.duplicated().sum())
