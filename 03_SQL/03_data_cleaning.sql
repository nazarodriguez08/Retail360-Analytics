USE Retail360_DB;
GO

-- Create clean customer dimension
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(region) AS region,
    COALESCE(NULLIF(TRIM(city), ''), 'Unknown') AS city,
    TRIM(segment) AS segment,
    CONVERT(DATE, signup_date, 23) AS signup_date
INTO dbo.dim_customers
FROM dbo.customers_raw;


-- Create clean product dimension
SELECT
    TRIM(product_id) AS product_id,
    TRIM(product_name) AS product_name,
    TRIM(category) AS category,
    TRIM(subcategory) AS subcategory,
    CONVERT(DECIMAL(10,2), list_price) AS list_price,
    CONVERT(DECIMAL(10,2), standard_cost) AS standard_cost
INTO dbo.dim_products
FROM dbo.products_raw;

-- Validate clean dimensions
SELECT COUNT(*) AS total_customers
FROM dbo.dim_customers;

SELECT COUNT(*) AS unknown_cities
FROM dbo.dim_customers
WHERE city = 'Unknown';

SELECT COUNT(*) AS total_products
FROM dbo.dim_products;

-- Review all sales statuses
SELECT status, COUNT(*) AS total
FROM dbo.sales_raw
GROUP BY status
ORDER BY total DESC;

-- Create clean sales fact table
SELECT DISTINCT
    TRIM(sale_line_id) AS sale_line_id,
    TRIM(order_id) AS order_id,
    CONVERT(DATE, order_date, 23) AS order_date,
    TRIM(customer_id) AS customer_id,
    TRIM(product_id) AS product_id,
    CONVERT(INT, quantity) AS quantity,
    CONVERT(DECIMAL(10,2), unit_price) AS unit_price,
    CONVERT(DECIMAL(10,2), unit_cost) AS unit_cost,
    CONVERT(DECIMAL(10,4), discount_pct) AS discount_pct,
    TRIM(channel) AS channel,
    TRIM(status) AS status
INTO dbo.fact_sales
FROM dbo.sales_raw;

-- Validate clean sales
SELECT
    COUNT(*) AS total_sales,
    COUNT(DISTINCT sale_line_id) AS unique_sales,
    COUNT(sale_line_id) -
    COUNT(DISTINCT sale_line_id) AS duplicate_sales,
    COUNT(*) - COUNT(sale_line_id) AS missing_ids
FROM dbo.fact_sales;

-- Validate cleaned categories
SELECT COUNT(*) AS remaining_spaces
FROM dbo.dim_products
WHERE DATALENGTH(category) <>
      DATALENGTH(TRIM(category));

-- Compare raw and clean salesS
SELECT
    (SELECT COUNT(*) FROM dbo.sales_raw) AS raw_rows,
    (SELECT COUNT(*) FROM dbo.fact_sales) AS clean_rows,
    (SELECT COUNT(*) FROM dbo.sales_raw) -
    (SELECT COUNT(*) FROM dbo.fact_sales) AS removed_rows;

-- Set primary key columns as NOT NULL
IF COLUMNPROPERTY(OBJECT_ID('dbo.dim_customers'),
    'customer_id', 'AllowsNull') = 1
    ALTER TABLE dbo.dim_customers
    ALTER COLUMN customer_id NVARCHAR(50) NOT NULL;

IF COLUMNPROPERTY(OBJECT_ID('dbo.dim_products'),
    'product_id', 'AllowsNull') = 1
    ALTER TABLE dbo.dim_products
    ALTER COLUMN product_id NVARCHAR(50) NOT NULL;

IF COLUMNPROPERTY(OBJECT_ID('dbo.fact_sales'),
    'sale_line_id', 'AllowsNull') = 1
    ALTER TABLE dbo.fact_sales
    ALTER COLUMN sale_line_id NVARCHAR(50) NOT NULL;
GO

-- Define primary keys
IF OBJECT_ID('dbo.PK_dim_customers', 'PK') IS NULL
    ALTER TABLE dbo.dim_customers
    ADD CONSTRAINT PK_dim_customers
    PRIMARY KEY (customer_id);

IF OBJECT_ID('dbo.PK_dim_products', 'PK') IS NULL
    ALTER TABLE dbo.dim_products
    ADD CONSTRAINT PK_dim_products
    PRIMARY KEY (product_id);

IF OBJECT_ID('dbo.PK_fact_sales', 'PK') IS NULL
    ALTER TABLE dbo.fact_sales
    ADD CONSTRAINT PK_fact_sales
    PRIMARY KEY (sale_line_id);
GO

-- Set foreign key columns as NOT NULL
ALTER TABLE dbo.fact_sales
ALTER COLUMN customer_id NVARCHAR(50) NOT NULL;

ALTER TABLE dbo.fact_sales
ALTER COLUMN product_id NVARCHAR(50) NOT NULL;
GO

-- Define foreign keys
ALTER TABLE dbo.fact_sales
ADD CONSTRAINT FK_sales_customers
FOREIGN KEY (customer_id)
REFERENCES dbo.dim_customers(customer_id);

ALTER TABLE dbo.fact_sales
ADD CONSTRAINT FK_sales_products
FOREIGN KEY (product_id)
REFERENCES dbo.dim_products(product_id);
GO

-- Validate database constraints
SELECT
    OBJECT_NAME(parent_object_id) AS table_name,
    name AS constraint_name,
    type_desc AS constraint_type
FROM sys.objects
WHERE type IN ('PK', 'F')
AND parent_object_id IN (
    OBJECT_ID('dbo.dim_customers'),
    OBJECT_ID('dbo.dim_products'),
    OBJECT_ID('dbo.fact_sales')
)
ORDER BY table_name, constraint_type;