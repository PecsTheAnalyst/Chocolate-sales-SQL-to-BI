/* =====================================================
   SECTION 1: GENERAL OVERVIEW – BI VIEWS
   ===================================================== */
   SELECT 
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.VIEWS
ORDER BY TABLE_SCHEMA, TABLE_NAME;

CREATE VIEW dbo.v_general_overview_kpis AS
SELECT
    SUM(Amount) AS Total_Sales,
    COUNT(*) AS Total_Shipments,
    SUM(Boxes) AS Total_Boxes,
    COUNT(CASE WHEN Boxes < 50 THEN 1 END) AS Low_Box_Shipments,
    ROUND(
        CAST(COUNT(CASE WHEN Boxes < 50 THEN 1 END) AS DECIMAL(10,4)) /
        CAST(COUNT(*) AS DECIMAL(10,4)),
        4
    ) AS LBS_Percent
FROM sales;



CREATE VIEW dbo.v_general_sales_by_geo AS
SELECT
    Geo,
    SUM(Amount) AS Total_Sales
FROM sales
GROUP BY Geo;



CREATE VIEW dbo.v_general_monthly_sales AS
SELECT
    DATETRUNC(MONTH, Date) AS Month,
    SUM(Amount) AS Total_Sales
FROM sales
GROUP BY DATETRUNC(MONTH, Date);




CREATE VIEW dbo.v_general_monthly_sales_mom AS
WITH MoM AS (
    SELECT
        YEAR(Date) AS Years,
        MONTH(Date) AS Months,
        SUM(Amount) AS Total_Sales
    FROM sales
    GROUP BY YEAR(Date), MONTH(Date)
)
SELECT
    Years,
    Months,
    Total_Sales,
    LAG(Total_Sales) OVER (ORDER BY Years, Months) AS Prev_Month_Sales,
    ROUND(
        (Total_Sales - LAG(Total_Sales) OVER (ORDER BY Years, Months)) * 100.0
        / NULLIF(LAG(Total_Sales) OVER (ORDER BY Years, Months), 0),
        2
    ) AS MoM_Growth_Percent
FROM MoM;



/* =====================================================
   SECTION 2: PRODUCT PERFORMANCE – BI VIEWS
   ===================================================== */

CREATE VIEW dbo.v_product_monthly_performance AS
SELECT
    DATETRUNC(MONTH, s.Date) AS Month,
    p.Product,
    SUM(s.Amount) AS Total_Sales,
    SUM(s.Boxes) AS Total_Boxes
FROM sales s
JOIN products p
    ON s.Product = p.Product_ID
GROUP BY DATETRUNC(MONTH, s.Date), p.Product;


--CREATE VIEW dbo.v_product_comparison_milk_vs_eclairs AS
--SELECT
--    p.Product,
--    SUM(s.Boxes) AS Total_Boxes
--FROM sales s
--JOIN products p
--    ON s.Product = p.Product_ID
----WHERE p.Product IN ('Milk Bars', 'Eclairs')
--GROUP BY p.Product;


--CREATE VIEW dbo.v_product_after_nines_nz_coverage AS
--SELECT
--    YEAR(s.Date) AS Year,
--    MONTH(s.Date) AS Month,
--    COUNT(*) AS Shipments
--FROM sales s
--JOIN products p ON s.Product = p.Product_ID
--JOIN geo g ON s.Geo = g.GeoID
--WHERE p.Product = 'After Nines'
--  AND g.Geo = 'New Zealand'
--GROUP BY YEAR(s.Date), MONTH(s.Date);

-- View: v_product_performance
CREATE VIEW dbo.v_product_performance AS
WITH ProductSales AS (
    SELECT 
        DATETRUNC(MONTH, s.Date) AS Month,
        p.Product,
        SUM(s.Amount) AS Total_Sales,
        SUM(s.Boxes) AS Total_Boxes,
        COUNT(*) AS Shipments,
        ROUND(SUM(s.Boxes)*1.0/COUNT(*),2) AS Avg_Boxes_Per_Shipment
    FROM sales s
    JOIN products p ON s.Product = p.Product_ID
    GROUP BY DATETRUNC(MONTH, s.Date), p.Product
)
SELECT *
FROM ProductSales;




/* =====================================================
   SECTION 3: SALES & CUSTOMER PERFORMANCE – BI VIEWS
   ===================================================== */

CREATE VIEW dbo.v_salesperson_performance AS
SELECT
    p.Sales_person,
    COUNT(*) AS Shipments,
    SUM(s.Amount) AS Total_Sales,
    SUM(s.Boxes) AS Total_Boxes,
    ROUND(
        CAST(COUNT(CASE WHEN s.Boxes < 50 THEN 1 END) AS DECIMAL(10,2)) * 100 /
        CAST(COUNT(*) AS DECIMAL(10,2)),
        2
    ) AS LBS_Percent
FROM people p
JOIN sales s
    ON p.SP_ID = s.Sales_Person
GROUP BY p.Sales_person;



CREATE VIEW dbo.v_salesperson_avg_boxes AS
SELECT
    p.Sales_person,
    COUNT(*) AS Shipments,
    SUM(s.Boxes) AS Total_Boxes,
    ROUND(SUM(s.Boxes) * 1.0 / COUNT(*), 2) AS Avg_Boxes_Per_Shipment
FROM sales s
JOIN people p
    ON s.Sales_Person = p.SP_ID
GROUP BY p.Sales_person;


CREATE VIEW dbo.v_monthly_customers_served AS
SELECT
    DATETRUNC(MONTH, Date) AS Month,
    COUNT(Customers) AS Total_Customers
FROM sales
GROUP BY DATETRUNC(MONTH, Date);


SELECT
    s.name AS schema_name,
    v.name AS view_name
FROM sys.views v
JOIN sys.schemas s
    ON v.schema_id = s.schema_id
ORDER BY schema_name, view_name;
