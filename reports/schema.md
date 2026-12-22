# Architecture and data dictionary

The [loader](../python/09_import_to_postgresql.py) creates tables in public in one transaction. [Schema SQL](../sql/01_database_schema.sql) adds nine primary keys, six foreign keys and lookup indexes. The Power BI model uses seven business tables and a calculated Calendar. Category translations are already merged into products.

|Table|Rows|Grain and fields|
|---|---:|---|
|orders|99,441|order_id key, customer_id reference, order_status, purchase, approval, handoff, receipt and promised timestamps. Purchase year, month and weekday derive from purchase time. delivery_days is elapsed days rounded to hundredths. delivery_status compares receipt and promise dates.|
|customers|99,441|customer_id per checkout. customer_unique_id identifies returning buyers. City, state and ZIP prefix describe the destination.|
|order_items|112,650|order_id + order_item_id key. Each unit references a product and seller. price and freight_value in BRL sum to total_item_value. shipping_limit_date is the shipping deadline.|
|payments|103,886|order_id + payment_sequential key. payment_value in BRL already covers the recorded transaction. Never multiply by payment_installments. payment_type identifies the method.|
|products|32,951|product_id key. Portuguese and English category, name and description lengths, photo count, grams and dimensions in centimetres. Source spelling of lenght retained.|
|categories|71|Portuguese product_category_name key to English translation. Incomplete coverage prevents a mandatory product foreign key.|
|sellers|3,095|seller_id key, origin ZIP prefix, city and state.|
|reviews|99,224|review_row_id database identity. review_id can repeat. order_id reference, 1–5 score, derived category, optional title and message, creation and answer dates.|
|geolocation|738,332|geolocation_id database identity, ZIP prefix, coordinates, city and state. Aggregate to one row per prefix before linking. Pad numeric prefixes to five digits for display.|

[ER diagram](database_erd.png) · [Business definitions](insights.md) · [Model filter paths](../powerbi/README.md)
