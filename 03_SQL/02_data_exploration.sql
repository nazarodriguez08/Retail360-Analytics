SELECT TOP 10 *
FROM dbo.customers_raw;

SELECT TOP 10 *
FROM dbo.products_raw;

SELECT TOP 10 *
FROM dbo.sales_raw;

SELECT * 
FROM dbo.customers_raw
WHERE city IS NULL;

SELECT COUNT (*) AS missing_city
FROM dbo.customers_raw
WHERE city IS NULL;

SELECT
    COUNT(*) AS total_customers,
    COUNT(*) - COUNT(city) AS missing_city,
    (COUNT(*) - COUNT(city)) * 100.0 / COUNT(*)
        AS missing_city_pct
FROM dbo.customers_raw;
 
 SELECT COUNT (*) AS missing_segment
 FROM dbo.customers_raw
 WHERE segment IS NULL;

 SELECT COUNT (*) AS missing_region
 FROM dbo.customers_raw
 WHERE region IS NULL;
 
  SELECT COUNT (*) AS missing_customer_id
 FROM dbo.customers_raw
 WHERE customer_id IS NULL;

  SELECT COUNT (*) AS missing_signup_date
 FROM dbo.customers_raw
 WHERE signup_date IS NULL;

 -- Check duplicate customer IDs
SELECT customer_id, COUNT(*) AS occurrences
FROM dbo.customers_raw
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- Check duplicate product IDs
SELECT product_id, COUNT(*) AS occurrences
FROM dbo.products_raw
GROUP BY product_id
HAVING COUNT(*) > 1;


-- Check duplicate sale line IDs
SELECT sale_line_id, COUNT(*) AS occurrences
FROM dbo.sales_raw
GROUP BY sale_line_id
HAVING COUNT(*) > 1;


-- Inspect duplicate sale
SELECT *
FROM dbo.sales_raw
WHERE sale_line_id = 'L000193';


-- Quantify duplicate sales
SELECT
    COUNT(*) AS total_sales,
    COUNT(DISTINCT sale_line_id) AS unique_sales,
    COUNT(sale_line_id) -
    COUNT(DISTINCT sale_line_id) AS duplicate_sales
FROM dbo.sales_raw;

 -- Check missing product data
SELECT
    COUNT(*) - COUNT(NULLIF(TRIM(product_id), '')) AS missing_id,
    COUNT(*) - COUNT(NULLIF(TRIM(product_name), '')) AS missing_name,
    COUNT(*) - COUNT(NULLIF(TRIM(category), '')) AS missing_category,
    COUNT(*) - COUNT(NULLIF(TRIM(subcategory), '')) AS missing_subcategory,
    COUNT(*) - COUNT(NULLIF(TRIM(list_price), '')) AS missing_price,
    COUNT(*) - COUNT(NULLIF(TRIM(standard_cost), '')) AS missing_cost
FROM dbo.products_raw;

-- Check missing sales data
SELECT
    COUNT(*) - COUNT(NULLIF(TRIM(sale_line_id), '')) AS missing_sale_id,
    COUNT(*) - COUNT(NULLIF(TRIM(order_id), '')) AS missing_order_id,
    COUNT(*) - COUNT(NULLIF(TRIM(order_date), '')) AS missing_date,
    COUNT(*) - COUNT(NULLIF(TRIM(customer_id), '')) AS missing_customer,
    COUNT(*) - COUNT(NULLIF(TRIM(product_id), '')) AS missing_product,
    COUNT(*) - COUNT(NULLIF(TRIM(quantity), '')) AS missing_quantity,
    COUNT(*) - COUNT(NULLIF(TRIM(unit_price), '')) AS missing_price,
    COUNT(*) - COUNT(NULLIF(TRIM(unit_cost), '')) AS missing_cost,
    COUNT(*) - COUNT(NULLIF(TRIM(discount_pct), '')) AS missing_discount,
    COUNT(*) - COUNT(NULLIF(TRIM(channel), '')) AS missing_channel,
    COUNT(*) - COUNT(NULLIF(TRIM(status), '')) AS missing_status
FROM dbo.sales_raw;

-- Check unnecessary spaces in categories
SELECT *
FROM dbo.products_raw
WHERE DATALENGTH(category) <> DATALENGTH(TRIM(category));

-- Check invalid sales values
SELECT *
FROM dbo.sales_raw
WHERE TRY_CONVERT(INT, quantity) IS NULL
   OR TRY_CONVERT(INT, quantity) <= 0
   OR TRY_CONVERT(DECIMAL(10,2), unit_price) IS NULL
   OR TRY_CONVERT(DECIMAL(10,2), unit_price) <= 0
   OR TRY_CONVERT(DECIMAL(10,2), unit_cost) IS NULL
   OR TRY_CONVERT(DECIMAL(10,2), unit_cost) < 0
   OR TRY_CONVERT(DECIMAL(10,2), discount_pct) IS NULL
   OR TRY_CONVERT(DECIMAL(10,2), discount_pct) NOT BETWEEN 0 AND 1
   OR TRY_CONVERT(DATE, order_date, 23) IS NULL;

   -- Check sales with unknown customers
SELECT s.*
FROM dbo.sales_raw AS s
LEFT JOIN dbo.customers_raw AS c
    ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Check sales with unknown products
SELECT s.*
FROM dbo.sales_raw AS s
LEFT JOIN dbo.products_raw AS p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Check conflicting duplicate sales
WITH distinct_sales AS (
    SELECT DISTINCT *
    FROM dbo.sales_raw
)
SELECT sale_line_id, COUNT(*) AS occurrences
FROM distinct_sales
GROUP BY sale_line_id
HAVING COUNT(*) > 1;


-- Check invalid customer data
SELECT *
FROM dbo.customers_raw
WHERE NULLIF(TRIM(customer_id), '') IS NULL
   OR NULLIF(TRIM(region), '') IS NULL
   OR NULLIF(TRIM(segment), '') IS NULL
   OR NULLIF(TRIM(signup_date), '') IS NULL
   OR TRY_CONVERT(DATE, signup_date, 23) IS NULL;


-- Check invalid product prices and costs
SELECT *
FROM dbo.products_raw
WHERE TRY_CONVERT(DECIMAL(10,2), list_price) IS NULL
   OR TRY_CONVERT(DECIMAL(10,2), list_price) <= 0
   OR TRY_CONVERT(DECIMAL(10,2), standard_cost) IS NULL
   OR TRY_CONVERT(DECIMAL(10,2), standard_cost) < 0;


-- Check customer segments
SELECT segment, COUNT(*) AS total
FROM dbo.customers_raw
GROUP BY segment;


-- Check order status
SELECT status, COUNT(*) AS total
FROM dbo.sales_raw
GROUP BY status;