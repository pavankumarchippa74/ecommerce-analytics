
import pandas as pd
from pathlib import Path
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.table import Table, TableStyleInfo
from openpyxl.formatting.rule import CellIsRule

DATA_PATH = Path(__file__).resolve().parents[1] / Path("data/processed")
REPORT_PATH = Path(__file__).resolve().parents[1] / Path("reports")
EXCEL_PATH = Path(__file__).resolve().parents[1] / Path("excel")

EXCEL_PATH.mkdir(parents=True, exist_ok=True)

print("Generating Excel report...")

# Create dataset summary
summary_data = []

for file in sorted(DATA_PATH.glob("cleaned_*.csv")):
    df = pd.read_csv(file)

    summary_data.append({
        "Dataset": file.stem,
        "Total Rows": len(df),
        "Total Columns": len(df.columns),
        "Missing Values": df.isnull().sum().sum(),
        "Duplicate Rows": df.duplicated().sum()
    })

summary = pd.DataFrame(summary_data)

# Load reports
datasets = {
    "Dataset Summary": summary,

    "Validation Report": pd.read_csv(
        DATA_PATH / "data_validation_report.csv"
    ),

    "Missing Values": pd.read_csv(
        DATA_PATH / "missing_values_report.csv"
    ),

    "Monthly Sales": pd.read_csv(
        REPORT_PATH / "monthly_sales.csv"
    ),

    "Top Categories": pd.read_csv(
        REPORT_PATH / "top_categories.csv"
    ),

    "Payment Methods": pd.read_csv(
        REPORT_PATH / "payment_methods.csv"
    ),

    "Customer Reviews": pd.read_csv(
        REPORT_PATH / "review_distribution.csv"
    ),

    "Delivery Performance": pd.read_csv(
        REPORT_PATH / "delivery_performance.csv"
    )
}

output_file = EXCEL_PATH / "ecommerce_analytics_report.xlsx"

# Generate Excel workbook
with pd.ExcelWriter(
    output_file, engine="openpyxl"
) as writer:

    for name, df in datasets.items():

        df.to_excel(
            writer,
            sheet_name=name,
            index=False
        )

        print(name, "worksheet created")

    workbook = writer.book

    # Format worksheets
    for index, sheet in enumerate(workbook.worksheets):

        for cell in sheet[1]:

            cell.font = Font(
                bold=True,
                color="FFFFFF"
            )

            cell.fill = PatternFill(
                fill_type="solid",
                fgColor="17365D"
            )

            cell.alignment = Alignment(
                horizontal="center"
            )

        sheet.freeze_panes = "A2"

        # Adjust column widths
        for column in sheet.columns:

            max_length = max(
                len(str(cell.value))
                if cell.value is not None else 0
                for cell in column
            )

            column_letter = get_column_letter(
                column[0].column
            )

            sheet.column_dimensions[
                column_letter
            ].width = min(max_length + 4, 55)

        # Create Excel tables
        table = Table(
            displayName=f"AnalyticsTable{index + 1}",
            ref=sheet.dimensions
        )

        table.tableStyleInfo = TableStyleInfo(
            name="TableStyleMedium2",
            showRowStripes=True
        )

        sheet.add_table(table)

    # Format validation results
    validation_sheet = workbook["Validation Report"]

    for row in validation_sheet.iter_rows(min_row=2):

        cell = row[2]

        if cell.value == "PASS":

            cell.fill = PatternFill(
                fill_type="solid",
                fgColor="C6EFCE"
            )

            cell.font = Font(
                bold=True,
                color="006100"
            )

        else:

            cell.fill = PatternFill(
                fill_type="solid",
                fgColor="FFC7CE"
            )

    # Highlight missing values
    missing_sheet = workbook["Missing Values"]

    missing_sheet.conditional_formatting.add(
        f"C2:C{missing_sheet.max_row}",
        CellIsRule(
            operator="greaterThan",
            formula=["0"],
            fill=PatternFill(
                fill_type="solid",
                fgColor="FFC7CE"
            )
        )
    )

    for cell in missing_sheet["D"][1:]:
        cell.number_format = '0.00"%"'

    # Format revenue
    for name in ["Monthly Sales", "Top Categories", "Payment Methods"]:

        sheet = workbook[name]

        for cell in sheet["B"][1:]:

            cell.number_format = '"R$" #,##0.00'


print("\nEXCEL REPORT CREATED SUCCESSFULLY!")
print("File location:", output_file)
print("Total worksheets: 8")
