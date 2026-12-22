# Olist Brazil | Sales, retention and delivery

**[Explore the live interactive portfolio](https://pavankumarchippa74.github.io/ecommerce-analytics/)** · [Run Streamlit](DEPLOY.md) · [Download Power BI resources](docs/powerbi-kit.zip)

![Executive overview in Streamlit](docs/view0.png)

The public report runs directly on GitHub Pages. The [five-view Streamlit app](app.py) uses pandas and Plotly with the same [reduced snapshot](build_dashboard.py). Neither needs database access. Run `python -m streamlit run app.py` after installing requirements. See [deployment and metric scope](DEPLOY.md) for filter behavior and Community Cloud setup.

![Python](https://img.shields.io/badge/Python-3.13-3776AB) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-336791) ![Excel](https://img.shields.io/badge/Excel-8_sheets-217346) ![Power BI](https://img.shields.io/badge/Power_BI-DAX-F2C811)

**How much did customers buy, who came back, and where should operations investigate delays?** This analysis connects orders to item prices, payments and reviews across the Brazilian Olist marketplace from September 2016 to October 2018.

[Business findings](reports/insights.md) · [Excel workbook](excel/ecommerce_analytics_report.xlsx) · [SQL](sql/) · [Power BI guide](powerbi/README.md) · [Verification](reports/verification.md)

|Metric|Verified result|Scope|
|---|---:|---|
|Merchandise revenue|R$13,221,498.11|Delivered item prices excluding freight|
|Delivered orders|96,478 of 99,441|97.02% of all orders|
|Average basket|R$137.04|Revenue per delivered order|
|Units sold|110,197|Delivered item rows|
|Distinct buyers|93,358|2,801 repeat buyers (3.00%)|
|Recorded payments|R$15,422,461.77|Delivered orders, across payment methods|
|On-time rate|93.23%|89,936 of 96,470 known outcomes|

![Monthly delivered merchandise sales in Brazilian reais](reports/monthly_sales.png)

**The largest service gap was on late orders.** On-time orders averaged 4.29 stars against 2.27 for late orders. Investigate interstate routes first. They averaged 15.17 days versus 7.95 within a state. Compare similar routes and products before assigning causes.

**Sales grew 161.59% in January–July 2018 versus the same period in 2017.** Health and beauty led merchandise sales. Test replenishment reminders with a holdout group and measure repeat purchases over equal follow-up windows.

## From source to decision

```mermaid
flowchart LR
    A[9 Olist CSVs] --> B[Python and pandas]
    B --> C[Validated tables]
    C --> D[Matplotlib and Excel]
    C --> E[PostgreSQL]
    E --> F[SQL cohorts and reconciliation]
    E --> G[Power Query and Power BI]
    G --> H[DAX checks]
```

- [python/](python/) profiles source files, removes duplicate rows, standardizes locations, translates categories, parses dates and checks keys. Missing translations use an unknown label. Delivery compares calendar dates against promises.
- [sql/](sql/) defines constraints and indexes, tests integrity and calculates growth, RFM segments, cohorts, category rankings and delivery performance. [Reconciliation](sql/09_reconciliation.sql) aggregates each child table to one row per order before joining.
- [reports/](reports/) contains aggregate CSVs, charts, the [database diagram](reports/database_erd.png) and [architecture and dictionary](reports/schema.md). [excel/](excel/) contains the eight-sheet quality and sales report.
- [powerbi/](powerbi/) contains [22 DAX definitions](powerbi/verification.dax) and tests for Executive Overview, Sales, Customer, Product and Delivery & Logistics Analytics. Calendar filters purchases, orders filter line items and payments independently. The local dashboard still needs visual review. The chart above comes from Python.

## Reproduce the analysis

Download the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and extract all nine original CSVs into `data/raw/`. Data-derived outputs here are cleaned, aggregated and visualized adaptations under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). The source files stay local.

Use Python 3.13, PostgreSQL 17 and PowerShell with PostgreSQL bin on PATH. Configure libpq authentication via pgpass.conf for a local role with database creation rights. Use a fresh database. The loader refuses existing tables. Run from the repository root.

```powershell
py -3.13 -m venv .venv
$py = ".venv\Scripts\python.exe"
& $py -m pip install -r requirements.txt
$env:PGUSER = "postgres"
$env:PGHOST = "localhost"
$env:PGPORT = "5432"
$env:PGDATABASE = "ecommerce_analytics"
createdb $env:PGDATABASE
if ($LASTEXITCODE) { throw "Choose a fresh database" }
Get-ChildItem python/0*.py | Sort-Object Name | ForEach-Object {
    & $py $_.FullName
    if ($LASTEXITCODE) { throw $_.Name }
}
Get-ChildItem sql/*.sql | Sort-Object Name | ForEach-Object {
    psql -X -v ON_ERROR_STOP=1 -f $_.FullName
    if ($LASTEXITCODE) { throw $_.Name }
}
```

Steps 01–07 work independently of PostgreSQL. Run 08–09 for connection and import. Credentials use libpq settings directly. No dotenv loader is required.

## Limits and next steps

Partial years, uneven follow-up and a R$2,688.02 payment residual limit interpretation. Revenue measures merchandise value, not marketplace profit. Next steps include investigating payment adjustments, testing 90-day retention and publishing reviewed dashboard images.

**Chippa Pavan Kumar** · [GitHub](https://github.com/pavankumarchippa74)
