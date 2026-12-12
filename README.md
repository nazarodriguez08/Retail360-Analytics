# Retail360 | Sales & Profitability Analytics

Proyecto de análisis de datos comerciales con SQL Server y Power BI, realizado por Nazarena Rodríguez. El objetivo es evaluar el desempeño de las ventas, identificar oportunidades de mejora de la rentabilidad y traducir los resultados en recomendaciones de negocio.

## Objetivos del análisis

- Analizar la evolución mensual de las ventas durante 2024 y 2025.
- Comparar el desempeño de las regiones, canales de venta y categorías de productos.
- Investigar las diferencias de rentabilidad mediante indicadores de ventas, costos, descuentos y composición de productos.
- Construir un informe interactivo y validar los indicadores principales con SQL Server.

## Herramientas y metodología

- **SQL Server / SSMS:** inspección de calidad de datos, exploración, limpieza, transformación, análisis comercial y validación de KPIs.
- **Power BI Desktop:** modelado de datos, visualización e interactividad mediante segmentadores de año y canal.
- **DAX:** medidas de ventas, costos, ganancia bruta, margen, pedidos, ticket promedio, unidades vendidas, descuento promedio y proporción de costos.

Se trabajó con tablas de clientes, productos y ventas. El modelo analítico utiliza `fact_sales`, `dim_customers`, `dim_products` y `dim_calendar`, además de una tabla independiente de medidas. Para los KPIs comerciales se consideran las ventas completadas (`Completed`), excluyendo las canceladas y devueltas. La ganancia se calcula como ventas netas de descuentos menos el costo de los productos; no representa utilidad neta después de todos los gastos operativos.

## Indicadores generales

| Indicador | Resultado |
| --- | ---: |
| Ventas totales | 1.663.690,24 |
| Costo total | 1.366.718,51 |
| Ganancia bruta | 296.971,73 |
| Margen de ganancia | 17,85 % |
| Total de pedidos | 3.446 |
| Ticket promedio | 482,79 |
| Unidades vendidas | 10.321 |
| Descuento promedio por línea de venta | 12,98 % |

Los importes se expresan en la unidad monetaria del conjunto de datos, sin asumir una divisa no documentada.

## Principales hallazgos

### 1. Concentración de ingresos y rentabilidad por categoría

| Categoría | Ventas | Ganancia bruta | Margen |
| --- | ---: | ---: | ---: |
| Home | 320.084,89 | 102.618,85 | 32,06 % |
| Clothing | 172.420,06 | 79.088,98 | 45,87 % |
| Technology | 1.081.429,92 | 62.906,24 | 5,82 % |
| Accessories | 89.755,37 | 52.357,66 | 58,33 % |

Technology concentra aproximadamente el 65 % de los ingresos, pero aporta alrededor del 21,2 % de la ganancia bruta. Home lidera la ganancia absoluta y Accessories presenta el mayor margen porcentual. El volumen de ventas no equivale necesariamente a una mayor rentabilidad.

### 2. Rendimiento regional

West lidera las ventas con aproximadamente 517,07 mil, frente a 289,78 mil de South. Sin embargo, South presenta un margen del 19,16 %, superior al 18,64 % de West. Esto justifica investigar oportunidades de crecimiento en South procurando preservar su margen.

### 3. Rendimiento por canal

Website concentra aproximadamente el 47,9 % de las ventas y presenta el margen más alto (18,10 %). Mobile App registra el ticket promedio más alto (497,79) y el margen más bajo (17,54 %). Su mayor participación de Technology en las ventas (aproximadamente 66 %) contribuye a explicar este resultado. Los descuentos promedio simples son similares entre canales; esto no permite descartar ni confirmar su impacto económico diferencial.

### 4. Evolución temporal

El gráfico mensual, ordenado cronológicamente, muestra un repunte de ventas en noviembre y diciembre de ambos años. Este patrón sugiere una posible estacionalidad, pero dos años de información no bastan para establecerla de manera concluyente ni atribuirla a campañas específicas.

## Recomendaciones de negocio

- Revisar los precios, costos y descuentos de Technology, priorizando los productos de menor margen y midiendo el efecto sobre la ganancia total.
- Evaluar estrategias de venta cruzada de accesorios con productos tecnológicos, sin asumir que un margen alto garantiza demanda adicional.
- Investigar las oportunidades de crecimiento en Mobile App y South mediante el volumen de pedidos, el ticket promedio y la composición de productos.
- Planificar inventario y campañas de fin de año con seguimiento de ventas y rentabilidad.

Los hallazgos son descriptivos y diagnósticos. Las recomendaciones son hipótesis de acción que requieren validación adicional antes de implementarse.

## Vistas del informe

### Resumen ejecutivo

![Resumen ejecutivo](Screenshots/01_Resumen_Ejecutivo.png)

### Análisis comercial

![Análisis comercial](Screenshots/02_Analisis_Comercial.png)

### Modelo de datos

![Modelo de datos](Screenshots/03_Modelo_de_Datos.png)

### Validación de KPIs

![Validación de KPIs](Screenshots/04_Validacion_KPIs.png)

## Estructura del proyecto

```text
01_Raw_Data/                 Datos originales
02_Clean_Data/               Tablas limpias exportadas
03_SQL/                      Scripts SQL
04_Power_BI/                 Informe interactivo PBIX
05_Dashboard/                Informe en PDF
06_Documentacion/            Documentación complementaria
Screenshots/                 Capturas del informe y del modelo
README.md                    Presentación del proyecto
```

### Scripts SQL

| Archivo | Propósito según su etapa |
| --- | --- |
| `01_data_validation.sql` | Validación de datos |
| `02_data_exploration.sql` | Exploración de datos |
| `03_data_cleaning.sql` | Limpieza y transformación |
| `04_business_analysis.sql` | Análisis de negocio |
| `S2_Validacion_KPIs.sql` | Validación de indicadores |

## Cómo consultar el proyecto

- Visualizar las capturas o abrir el informe PDF de `05_Dashboard/` sin instalar Power BI.
- Abrir el archivo PBIX de `04_Power_BI/` en Power BI Desktop para explorar el informe interactivo.
- Consultar los scripts de `03_SQL/` y las tablas de datos disponibles para revisar el proceso. Para actualizar desde SQL Server puede ser necesario configurar la conexión local y recrear la base de datos; las instrucciones de instalación y ejecución completa todavía deben verificarse.

## Alcance y limitaciones

Los umbrales del formato condicional (10 % y 30 %) son criterios visuales de análisis, no metas oficiales del negocio. Las conclusiones se limitan a los datos y costos disponibles. La procedencia, licencia y autorización de publicación de los datos deben verificarse antes de distribuirlos, incluso si están incorporados al PBIX.

**Autora:** Nazarena Rodríguez · Proyecto de portfolio de Data Analytics.
