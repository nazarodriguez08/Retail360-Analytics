USE Retail360_DB;
GO

WITH Metricas AS (
    SELECT
        SUM(quantity * unit_price * 
            (1 - discount_pct)) AS Ventas_Totales,
        SUM(quantity * unit_cost) AS Costo_Total,
        SUM(quantity) AS Unidades_Vendidas,
        COUNT(DISTINCT order_id) AS Total_Pedidos
    FROM dbo.fact_sales
    WHERE status = 'Completed'
)

SELECT
    ROUND(Ventas_Totales, 2) AS Ventas_Totales,
    ROUND(Costo_Total, 2) AS Costo_Total,
    ROUND(Ventas_Totales - Costo_Total, 2) 
        AS Ganancia_Total,
    ROUND(
        (Ventas_Totales - Costo_Total) * 100.0 /
        NULLIF(Ventas_Totales, 0), 2
    ) AS Margen_Ganancia_Pct,
    Unidades_Vendidas,
    Total_Pedidos,
    ROUND(Ventas_Totales / 
        NULLIF(Total_Pedidos, 0), 2
    ) AS Ticket_Promedio
FROM Metricas;