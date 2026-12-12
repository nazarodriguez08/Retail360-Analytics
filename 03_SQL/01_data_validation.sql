USE Retail360_DB;
GO

-- Validate customers
SELECT COUNT(*) AS total_customers
FROM dbo.customers_raw;

-- Validate products
SELECT COUNT(*) AS total_products
FROM dbo.products_raw;

-- Validate sales
SELECT COUNT(*) AS total_sales
FROM dbo.sales_raw;