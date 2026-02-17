# 🍫 Chocolate Sales Analytics — SQL to Power BI

> **End-to-end business intelligence project**: raw sales data transformed through SQL views into a fully interactive, multi-page Power BI dashboard tracking $43.56M in global chocolate sales across 7,620+ shipments.

---

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Key Business Metrics](#-key-business-metrics)
- [Dashboard Pages](#-dashboard-pages)
- [Repository Structure](#-repository-structure)
- [SQL Views — Data Layer](#-sql-views--data-layer)
- [Power BI Report](#-power-bi-report)
- [Data Model](#-data-model)
- [How to Run This Project](#-how-to-run-this-project)
- [Key Insights](#-key-insights)
- [Tools & Technologies](#-tools--technologies)
- [Author](#-author)

---

## 📌 Project Overview

This project demonstrates the full **SQL → Power BI** analytics workflow for a fictional global chocolate company — **Squillion**. Starting from raw transactional sales data stored in a SQL Server database, the project:

1. **Designs and creates SQL views** to pre-aggregate and transform data for reporting.
2. **Connects Power BI** directly to those views as the data source.
3. **Builds a 3-page interactive dashboard** covering Sales Overview, Product Performance, and Salesperson Performance.

The goal is to provide business stakeholders with a single-pane-of-glass view of company performance, filterable by **Year/Month**, **Team**, and **Product Size**.

---

## 📊 Key Business Metrics

| Metric | Value |
|---|---|
| **Total Sales Revenue** | $43.56M |
| **Total Shipments (Orders)** | 7,620 |
| **Total Boxes Shipped** | 2.90M |
| **Total Customers** | 1.23M |
| **Avg Sale per Shipment** | $5,720 |
| **Avg Boxes per Shipment** | 380.90 |
| **Avg Customers per Shipment** | 161.87 |
| **Top Region by Sales** | New Zealand ($7.44M) |
| **Top Product Category** | Bars (49.92%) |
| **Top Sales Team** | Delish ($13.85M) |

---

## 🖥️ Dashboard Pages

### Page 1 — Sales Overview
[Sales Overview]<img width="1288" height="787" alt="Screenshot 2026-02-16 124210" src="https://github.com/user-attachments/assets/b4e89079-e883-4a87-bf3f-18e97343c52e" />


The executive summary page. Key components:
- **KPI Cards** — Total Sales, Total Orders, Total Boxes, Total Customers (with averages)
- **Total Boxes by Geo** — Horizontal bar chart ranking 6 countries (New Zealand leads with 493K boxes)
- **Sales by Category** — Donut chart: Bars 49.92% / Bites 32.09% / Others 17.99%
- **Total Sales by Team** — Donut chart: Delish $13.85M / Yummies $12.53M / Jucies $10.27M
- **Total Sales by Geo, Date and Size** — Interactive world map with date/size drill-through
- **Monthly Sales Trend** — Stacked area chart by category (Bars, Bites, Others) from Apr 2021 to Mar 2022
- **Team Profitability Table** — All 19 salespersons with Total Sales, Total Orders, Total Boxes, and star rating

---

### Page 2 — Product Performance
<img width="1291" height="789" alt="Screenshot 2026-02-16 124242" src="https://github.com/user-attachments/assets/1ea25d35-8721-49dd-b1ce-f1527e79ace4" />

Deep-dive into product-level analytics:
- **KPI Bar** — Total Sales, Total Orders, Avg Boxes, Total Customers
- **Product Trends** — Ranked horizontal bar chart showing top months by revenue (Dec 2021: $0.80M peak)
- **Most Ordered Products from Customers** — Clustered bar comparing Total Boxes vs. Total Customers per product; Orange Choco tops both at 59.45K customers
- **Most Expensive Products per Box** — Value-per-box ranking; Almond Choco is most premium at $9.60/box
- **Sales by Category** — Embedded donut chart for quick reference

---

### Page 3 — Salesperson Performance
<img width="1287" height="790" alt="Screenshot 2026-02-16 124306" src="https://github.com/user-attachments/assets/20cdd752-d9b6-427c-8b74-4fa90ade510b" />


Individual sales rep analytics:
- **Highest Boxes by Salesperson** — Roddy Speechley leads with 269 shipments
- **Avg Sales by Salesperson** — Wilone O'Kielt tops at 6.2K avg per order
- **Lowest Box Shipments (LBS%)** — Identifies reps with highest % of small orders (<50 boxes); Marney O'Breen at 41.20%
- **Most Profitable Salespersons** — Full table with Total Sales, Total Orders, Monthly Box Trend sparklines, and star profitability rating
- **MoM Growth Sparklines** — Inline trend charts per rep in the LBS table

---

## 📁 Repository Structure

```
chocolate-sales-bi/
│
├── 📄 README.md                          ← You are here
├── 📊 SQL_TO_BI_work.pbix                ← Power BI Desktop file (full report)
│
├── sql/
│   └── 📝 Chocolatesalesviews.sql        ← All SQL view definitions (3 sections)
│
├── assets/
│   └── screenshots/
│       ├── 🖼️ 01_sales_overview.png      ← Dashboard page 1
│       ├── 🖼️ 02_product_performance.png ← Dashboard page 2
│       └── 🖼️ 03_salesperson_performance.png ← Dashboard page 3
│
└── docs/
    └── 📋 Chocolate_Sales_Dashboard_Report.pdf ← Full exported report (PDF)
```

---

## 🗄️ SQL Views — Data Layer

The file `sql/Chocolatesalesviews.sql` contains **10 SQL views** organised into 3 business sections. All views are created in the `dbo` schema and target SQL Server (uses `DATETRUNC`, `LAG`, `NULLIF`).

### Underlying Tables

| Table | Description |
|---|---|
| `sales` | Transactional fact table — Date, Amount, Boxes, Geo, Product, Sales_Person, Customers |
| `products` | Product dimension — Product_ID, Product name, Category, Size |
| `people` | Salesperson dimension — SP_ID, Sales_person, Team |
| `geo` | Geography dimension — GeoID, Geo |

---

### Section 1 — General Overview Views

#### `dbo.v_general_overview_kpis`
Top-level KPI aggregation used for the headline cards.

```sql
CREATE VIEW dbo.v_general_overview_kpis AS
SELECT
    SUM(Amount)       AS Total_Sales,
    COUNT(*)          AS Total_Shipments,
    SUM(Boxes)        AS Total_Boxes,
    COUNT(CASE WHEN Boxes < 50 THEN 1 END) AS Low_Box_Shipments,
    ROUND(
        CAST(COUNT(CASE WHEN Boxes < 50 THEN 1 END) AS DECIMAL(10,4)) /
        CAST(COUNT(*) AS DECIMAL(10,4)), 4
    ) AS LBS_Percent
FROM sales;
```
> **LBS (Low Box Shipments)** = shipments with fewer than 50 boxes. The LBS% is a key operational efficiency metric tracked per salesperson.

---

#### `dbo.v_general_sales_by_geo`
Total sales revenue grouped by geographic region.

```sql
CREATE VIEW dbo.v_general_sales_by_geo AS
SELECT Geo, SUM(Amount) AS Total_Sales
FROM sales
GROUP BY Geo;
```

---

#### `dbo.v_general_monthly_sales`
Monthly sales totals using `DATETRUNC` to normalise to the first of each month.

```sql
CREATE VIEW dbo.v_general_monthly_sales AS
SELECT
    DATETRUNC(MONTH, Date) AS Month,
    SUM(Amount)            AS Total_Sales
FROM sales
GROUP BY DATETRUNC(MONTH, Date);
```

---

#### `dbo.v_general_monthly_sales_mom`
Month-over-Month (MoM) growth calculation using a window function.

```sql
CREATE VIEW dbo.v_general_monthly_sales_mom AS
WITH MoM AS (
    SELECT
        YEAR(Date) AS Years, MONTH(Date) AS Months,
        SUM(Amount) AS Total_Sales
    FROM sales
    GROUP BY YEAR(Date), MONTH(Date)
)
SELECT
    Years, Months, Total_Sales,
    LAG(Total_Sales) OVER (ORDER BY Years, Months) AS Prev_Month_Sales,
    ROUND(
        (Total_Sales - LAG(Total_Sales) OVER (ORDER BY Years, Months)) * 100.0
        / NULLIF(LAG(Total_Sales) OVER (ORDER BY Years, Months), 0), 2
    ) AS MoM_Growth_Percent
FROM MoM;
```
> Uses `LAG()` window function. `NULLIF(..., 0)` prevents division-by-zero on the first month.

---

### Section 2 — Product Performance Views

#### `dbo.v_product_monthly_performance`
Monthly sales and box volumes broken down by product name (joins `products` table).

```sql
CREATE VIEW dbo.v_product_monthly_performance AS
SELECT
    DATETRUNC(MONTH, s.Date) AS Month,
    p.Product,
    SUM(s.Amount) AS Total_Sales,
    SUM(s.Boxes)  AS Total_Boxes
FROM sales s
JOIN products p ON s.Product = p.Product_ID
GROUP BY DATETRUNC(MONTH, s.Date), p.Product;
```

---

#### `dbo.v_product_performance`
Most comprehensive product view — includes shipment count and average boxes per shipment.

```sql
CREATE VIEW dbo.v_product_performance AS
WITH ProductSales AS (
    SELECT
        DATETRUNC(MONTH, s.Date)             AS Month,
        p.Product,
        SUM(s.Amount)                         AS Total_Sales,
        SUM(s.Boxes)                          AS Total_Boxes,
        COUNT(*)                              AS Shipments,
        ROUND(SUM(s.Boxes)*1.0/COUNT(*), 2)  AS Avg_Boxes_Per_Shipment
    FROM sales s
    JOIN products p ON s.Product = p.Product_ID
    GROUP BY DATETRUNC(MONTH, s.Date), p.Product
)
SELECT * FROM ProductSales;
```

---

### Section 3 — Salesperson Performance Views

#### `dbo.v_salesperson_performance`
Full performance summary per sales rep including LBS%.

```sql
CREATE VIEW dbo.v_salesperson_performance AS
SELECT
    p.Sales_person,
    COUNT(*)        AS Shipments,
    SUM(s.Amount)   AS Total_Sales,
    SUM(s.Boxes)    AS Total_Boxes,
    ROUND(
        CAST(COUNT(CASE WHEN s.Boxes < 50 THEN 1 END) AS DECIMAL(10,2)) * 100 /
        CAST(COUNT(*) AS DECIMAL(10,2)), 2
    ) AS LBS_Percent
FROM people p
JOIN sales s ON p.SP_ID = s.Sales_Person
GROUP BY p.Sales_person;
```

---

#### `dbo.v_salesperson_avg_boxes`
Average boxes per shipment per salesperson — efficiency metric.

```sql
CREATE VIEW dbo.v_salesperson_avg_boxes AS
SELECT
    p.Sales_person,
    COUNT(*)                              AS Shipments,
    SUM(s.Boxes)                          AS Total_Boxes,
    ROUND(SUM(s.Boxes) * 1.0 / COUNT(*), 2) AS Avg_Boxes_Per_Shipment
FROM sales s
JOIN people p ON s.Sales_Person = p.SP_ID
GROUP BY p.Sales_person;
```

---

#### `dbo.v_monthly_customers_served`
Count of customers served per month.

```sql
CREATE VIEW dbo.v_monthly_customers_served AS
SELECT
    DATETRUNC(MONTH, Date) AS Month,
    COUNT(Customers)        AS Total_Customers
FROM sales
GROUP BY DATETRUNC(MONTH, Date);
```

---

## 📐 Data Model

```
┌─────────────┐       ┌──────────────┐       ┌──────────────┐
│   products  │       │    sales     │       │    people    │
│─────────────│       │──────────────│       │──────────────│
│ Product_ID  │◄──────│ Product (FK) │       │ SP_ID        │◄──┐
│ Product     │       │ Date         │       │ Sales_person │   │
│ Category    │       │ Amount       │       │ Team         │   │
│ Size        │       │ Boxes        │       └──────────────┘   │
└─────────────┘       │ Geo (FK)     │──────►┌──────────────┐   │
                      │ Sales_Person │───────│     geo      │   │
                      │ Customers    │       │──────────────│   │
                      └─────────────┘       │ GeoID        │   │
                             │              │ Geo          │   │
                             │              └──────────────┘   │
                             └──────────────────────────────────┘
```

**Star schema** — `sales` is the central fact table with foreign keys to three dimension tables.

---

## 🚀 How to Run This Project

### Prerequisites
- **SQL Server** 2019+ (or Azure SQL) — for running the SQL views
- **Power BI Desktop** (free) — for opening the `.pbix` file

---

### Step 1 — Set Up the Database

```sql
-- 1. Create a new database
CREATE DATABASE ChocolateSalesDB;
USE ChocolateSalesDB;

-- 2. Create your base tables (sales, products, people, geo)
--    and load your data

-- 3. Run the views script
-- File: sql/Chocolatesalesviews.sql
```

Execute the full contents of `sql/Chocolatesalesviews.sql` in SQL Server Management Studio (SSMS) or Azure Data Studio.

To verify all views were created successfully:

```sql
SELECT
    s.name  AS schema_name,
    v.name  AS view_name
FROM sys.views v
JOIN sys.schemas s ON v.schema_id = s.schema_id
ORDER BY schema_name, view_name;
```

Expected output — 10 views in the `dbo` schema:

| schema_name | view_name |
|---|---|
| dbo | v_general_monthly_sales |
| dbo | v_general_monthly_sales_mom |
| dbo | v_general_overview_kpis |
| dbo | v_general_sales_by_geo |
| dbo | v_monthly_customers_served |
| dbo | v_product_monthly_performance |
| dbo | v_product_performance |
| dbo | v_salesperson_avg_boxes |
| dbo | v_salesperson_performance |

---

### Step 2 — Open the Power BI Report

1. Download and install [Power BI Desktop](https://powerbi.microsoft.com/desktop/)
2. Open `SQL_TO_BI_work.pbix` - [PowerBI Report](https://app.powerbi.com/links/g81sgWJwVm?ctid=51a04ec3-152b-485d-89f3-178017178a33&pbi_source=linkShare)
3. When prompted, update the data source connection:
   - Go to **Home → Transform Data → Data Source Settings**
   - Update the **Server** and **Database** name to match your SQL Server instance
4. Click **Refresh** to load live data

---

### Step 3 — Explore the Dashboard

Use the left navigation buttons to move between pages:
- **Sales Overview** — Executive summary
- **Product Performance** — Product-level insights
- **Salesperson Performance** — Rep-level analytics

Use the slicers on the left panel to filter:
- `Year Month` — Filter by specific month
- `Team` — Filter by Delish, Yummies, or Jucies
- `Size` — Filter by product size

---

## 💡 Key Insights

### 🌍 Geography
- Sales are remarkably **balanced across all 6 regions** — a spread of only ~$430K between the highest (New Zealand $7.44M) and lowest (USA $7.01M).
- New Zealand leads in both **boxes shipped (493K) and revenue**, suggesting higher avg order values.

### 🍫 Products
- **Bars dominate** at 49.92% of revenue, nearly half the business.
- **Almond Choco** is the most premium product at **$9.60 per box** — more than 3× the price of budget products like 99% Dark & Pure ($2.50).
- **Orange Choco** is the top product by customer reach (59.45K customers).
- **December 2021** was the peak month at $0.80M — likely seasonal demand.

### 👤 Salespersons
- **Wilone O'Kielt** (Team Delish) has the highest average sale value at $6.2K/order.
- **Roddy Speechley** ships the most boxes (269 shipments) but Wilone earns more per sale.
- **Marney O'Breen** has the highest LBS% (41.20%) — the most small-box shipments, indicating potential inefficiency or a different customer segment.
- Top 3 teams by revenue: Delish ($13.85M) > Yummies ($12.53M) > Jucies ($10.27M).

### 📅 Trends
- Sales generally **trended upward** through 2021, peaking in late 2021 (Nov–Dec).
- Early 2022 data (Jan–Mar) is available and continues the high-volume pattern.

---

## 🛠️ Tools & Technologies

| Tool | Purpose |
|---|---|
| **SQL Server 2019+** | Database engine, view creation, window functions |
| **SSMS / Azure Data Studio** | SQL development environment |
| **Power BI Desktop** | Dashboard design and publishing |
| **DAX** | Calculated measures inside Power BI |
| **Power Query (M)** | Data transformation layer in Power BI |

### SQL Features Used
- `CREATE VIEW` — Reusable virtual tables for BI consumption
- `DATETRUNC(MONTH, ...)` — Date normalisation for monthly grouping
- `LAG()` — Window function for MoM comparisons
- `NULLIF()` — Safe division (prevents divide-by-zero)
- `CTE (WITH ...)` — Intermediate aggregation for readability
- `ROUND(..., n)` — Controlled decimal precision for KPIs
- `CASE WHEN` — Conditional counting (Low Box Shipments metric)
- Multi-table `JOIN` — Linking fact and dimension tables

---

## 👤 Author

**PecsTheAnalyst**
- *"Data into Life"*
- Dashboard built: February 2026

---

## 📄 License

This project is for portfolio and educational purposes.  
Feel free to fork, adapt, or use the SQL patterns in your own projects.

---

*Built with SQL Server + Power BI Desktop*
