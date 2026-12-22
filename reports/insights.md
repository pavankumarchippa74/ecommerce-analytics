# Where Olist could improve the customer experience

**Investigate interstate delays first.** Among delivered orders with known durations, 61,648 exclusively interstate orders averaged 15.17 days, compared with 7.95 for 34,575 same-state orders. Another 247 mixed orders averaged 6.88 days. Each order belongs to one group. Compare carriers within the same route and product class before changing delivery promises.

|Delivery vs promise|Orders|Orders with reviews|Mean score out of 5|
|---|---:|---:|---:|
|On time|89,936|89,443|4.29|
|Late|6,534|6,381|2.27|
|Unknown|8|Excluded|Excluded|

[Delivery SQL](../sql/07_delivery_analysis.sql) averages reviews within each order first. The two-point gap is an association. Test proactive delay messages on at-risk routes and track ratings and subsequent purchases against a control group.

## Sales and retention

- Delivered merchandise reached R$13,221,498.11. January–July 2018 grew 161.59% against the same months of 2017. July 2018 reached R$867,953.46, up 1.39% from June and 80.22% year over year. Delivered purchases end August 29, so avoid full-year comparisons. [Monthly data](monthly_sales.csv)
- Health and beauty led at R$1,233,131.72, followed by watches and gifts at R$1,166,176.98 and bed, bath and table at R$1,023,434.76. São Paulo state accounted for R$5,067,633.16, ahead of Rio de Janeiro at R$1,759,651.13. Test local inventory placement in SP after checking category demand by state and fulfillment costs.
- Of 93,358 buyers, 90,557 purchased once and 2,801 purchased repeatedly. Average sales were R$141.62 per buyer. Test replenishment reminders for health and beauty. Measure second orders within 90 days using cohorts with a full follow-up period. The observed 3.00% repeat rate gives late entrants less time to return.
- 625 of 99,441 orders were canceled (0.63%). February 2018 recorded 73 cancellations and August 84. Compare rates by purchase cohort after allowing orders to mature. Counts alone cannot establish deterioration.

## What customers paid

Credit cards accounted for R$12,101,094.88 of R$15,422,461.77 in [delivered payments](payment_methods.csv). Monitor card checkout failures separately from boleto, vouchers and debit. Split payments mean a single order can use several methods.

[Order reconciliation](../sql/09_reconciliation.sql) separates R$13,221,498.11 in item prices and R$2,198,275.64 in freight. Recorded payments exceed their sum by **R$2,688.02**. There are 569 orders with a nonzero difference and one delivered order without a payment row. Investigate source adjustments before treating the residual as income. The files do not establish its cause.
