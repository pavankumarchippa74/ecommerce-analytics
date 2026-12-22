# Power BI Desktop • implementation checklist

The original Ecommerce_Sales_Analytics.pbix remains local. The following changes are pending in the saved report. Work on a copy. Open **DAX query view → New query**, paste [verification.dax](verification.dax) and run. Query definitions override measures for this test only. Review the differences and use **Update model with changes** for Total Payment Value, Average Delivery Time, Previous Month Revenue, Previous Year Revenue and both growth measures. Save As a separate PBIX and rerun the EVALUATE section alone.

The original payment sum covers all statuses (R$16,008,872.12). The revised sum covers delivered orders. Average Delivery Time previously counted calendar boundaries (12.50 days). The replacement uses elapsed days (12.56). The period guards suppress misleading comparisons across multiple years or months. Use consecutive date selections.

## Model observed through the Tabular Object Model

All seven business relationships are active. Calendar[Date] filters orders[purchase_date]. Orders filter order_items, payments and reviews on order_id. Products and sellers filter items on their respective IDs. These six paths are single direction, one to many. Customers and orders have a bidirectional one-to-one customer_id link. Keep this while the keys remain unique. It allows purchase dates to filter customer_unique_id. Never join payments to items directly.

In Power Query check purchase_date is Date and payment_value and price are fixed decimal. Mark Calendar as the date table on Date. For full-year boundaries use the following calendar expression and restrict visible months to the observation period.

```dax
Calendar = CALENDAR(DATE(YEAR(MIN(orders[purchase_date])),1,1),
                    DATE(YEAR(MAX(orders[purchase_date])),12,31))
```

Month_Name already sorts by Month_Number. Use Calendar[Year_Month] (yyyy-MM) for multi-year charts. Choose **… → Sort axis → Year_Month → Ascending**. Format sales, payment, prior revenue and average spend measures as R$ with two decimals. Use percentages with two decimals for rates and growth.

## Visual acceptance tests still pending

1. **Executive Overview** — Clear filters. Verify 99,441 orders, 96,478 delivered, R$13,221,498.11 revenue and R$137.04 average delivered basket. Keep status filters off these cards.
2. **Sales Analytics** — Use clustered columns for revenue and a line on the secondary percentage axis for monthly growth. Set payment chart category to payments[payment_type] and values to Total Payment Value. Credit cards should show R$12,101,094.88. Disable payment-method interactions with merchandise cards because methods do not filter items.
3. **Customer Analytics** — Use Calendar dates and Total Customers. June 2018 should show 6,061 buyers and July 6,100 (6,042 one-time plus 58 repeat). Repeat means two delivered orders inside the selection.
4. **Product Analytics** — Clear visual, page, synced slicer and drill-through filters. Rebind cards to Total Products Sold (110,197 units) and Total Revenue. Rebuild the trend with Calendar[Year_Month] and Total Revenue. Check July 2018 at R$867,953.46 before adding category filters. Apply **Filters on this visual → product_category_name_english → Top N → Top 10 → By value Total Revenue → Apply filter**, then sort descending. Health and beauty should lead. Use item-based metrics because product filters stop at items.
5. **Delivery & Logistics Analytics** — Show 97.02% delivery success, 93.23% on time and 0.63% cancellation. Keep eight unknown deliveries outside the on-time denominator.

Use **Format → Edit interactions** to check each date and state slicer across cards and charts. Reset and repeat after reopening. Align cards with Distribute horizontally, use consistent Segoe UI labels, navy sales, teal on-time and orange late. Check clipping at fit-to-page. Export reviewed pages without identifiers to screenshots/. No visual or screenshot is certified here.
