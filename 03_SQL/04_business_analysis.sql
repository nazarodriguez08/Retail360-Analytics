USE Retail360_DB;
GO

-- Calculate core business KPIs
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units,
    ROUND(SUM(quantity * unit_price *
        (1 - discount_pct)), 2) AS total_revenue,
    ROUND(SUM(quantity * unit_cost), 2) AS total_cost,
    ROUND(SUM(quantity * unit_price *
        (1 - discount_pct) -
        quantity * unit_cost), 2) AS total_profit
FROM dbo.fact_sales
WHERE status = 'Completed';

-- Calculate profit margin and average order value
SELECT
    ROUND(
        SUM(quantity * unit_price *
        (1 - discount_pct) - quantity * unit_cost)
        * 100.0 /
        NULLIF(SUM(quantity * unit_price *
        (1 - discount_pct)), 0), 2
    ) AS profit_margin_pct,

    ROUND(
        SUM(quantity * unit_price *
        (1 - discount_pct)) /
        NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS average_order_value

FROM dbo.fact_sales
WHERE status = 'Completed';

-- Annual sales performance
SELECT
    YEAR(order_date) AS sales_year,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_units,
    ROUND(SUM(quantity * unit_price *
        (1 - discount_pct)), 2) AS total_revenue,
    ROUND(SUM(quantity * unit_price *
        (1 - discount_pct) -
        quantity * unit_cost), 2) AS total_profit
FROM dbo.fact_sales
WHERE status = 'Completed'
GROUP BY YEAR(order_date)
ORDER BY sales_year;

-- Annual profitability by category
SELECT
    YEAR(s.order_date) AS sales_year,
    p.category,
    SUM(s.quantity) AS total_units,
    ROUND(SUM(s.quantity * s.unit_price *
        (1 - s.discount_pct)), 2) AS revenue,
    ROUND(SUM(s.quantity * s.unit_price *
        (1 - s.discount_pct) -
        s.quantity * s.unit_cost), 2) AS profit
FROM dbo.fact_sales AS s
INNER JOIN dbo.dim_products AS p
    ON s.product_id = p.product_id
WHERE s.status = 'Completed'
GROUP BY YEAR(s.order_date), p.category
ORDER BY sales_year, profit DESC;

-- Annual discount and cost analysis
SELECT
    YEAR(order_date) AS sales_year,
    ROUND(AVG(discount_pct) * 100, 2)
        AS avg_discount_pct,
    ROUND(SUM(quantity * unit_price *
        discount_pct), 2) AS total_discounts,
    ROUND(SUM(quantity * unit_cost), 2)
        AS total_cost
FROM dbo.fact_sales
WHERE status = 'Completed'
GROUP BY YEAR(order_date)
ORDER BY sales_year;

-- Sales performance by region
SELECT
    c.region,
    COUNT(DISTINCT s.order_id) AS total_orders,
    ROUND(SUM(s.quantity * s.unit_price *
        (1 - s.discount_pct)), 2) AS revenue,
    ROUND(SUM(s.quantity * s.unit_price *
        (1 - s.discount_pct) -
        s.quantity * s.unit_cost), 2) AS profit
FROM dbo.fact_sales AS s
INNER JOIN dbo.dim_customers AS c
    ON s.customer_id = c.customer_id
WHERE s.status = 'Completed'
GROUP BY c.region
ORDER BY revenue DESC;

-- Validate annual date coverage
SELECT
    YEAR(order_date) AS sales_year,
    MIN(order_date) AS first_date,
    MAX(order_date) AS last_date,
    COUNT(DISTINCT MONTH(order_date)) AS months
FROM dbo.fact_sales
GROUP BY YEAR(order_date)
ORDER BY sales_year;

-- Technology profitability investigation
SELECT
    YEAR(s.order_date) AS sales_year,
    ROUND(AVG(s.discount_pct) * 100, 2)
        AS avg_discount_pct,
    ROUND(SUM(s.quantity * s.unit_cost), 2)
        AS total_cost,
    ROUND(SUM(s.quantity * s.unit_price *
        s.discount_pct), 2) AS total_discounts,
    ROUND(SUM(s.quantity * s.unit_cost) / 
        NULLIF(SUM(s.quantity), 0), 2)
        AS avg_cost_per_unit
FROM dbo.fact_sales AS s
INNER JOIN dbo.dim_products AS p
    ON s.product_id = p.product_id
WHERE s.status = 'Completed'
AND p.category = 'Technology'
GROUP BY YEAR(s.order_date)
ORDER BY sales_year;