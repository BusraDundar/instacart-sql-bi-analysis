# Instacart Market Basket & Customer Reorder Analysis (T-SQL & BI)

End-to-end exploratory data analysis, relational modeling, and multi-platform business intelligence dashboards built on **32.4M+ Instacart grocery order records** (3M+ orders across 206K+ unique users). The project transforms raw transactional logs into an optimized T-SQL analytical `VIEW` layer powering both **Google Looker Studio** and **Power BI Desktop**.

🔗 **Live Interactive Dashboard:** [View on Looker Studio](https://lookerstudio.google.com/reporting/91478fe1-0619-4d30-8f62-4376190801de)

### Power BI Executive Dashboard
![Power BI Executive Dashboard](docs/powerbi_dashboard.png)

### Looker Studio Interactive Dashboard
![Looker Studio Dashboard](docs/dashboard_preview.png)

---

## Business Objectives
- **Assortment & Pareto Optimization:** Identify highest-volume departments and aisles across 32.43M unit sales.
- **Peak Demand & Logistics Planning:** Map order volume across days of the week and hours of the day to optimize delivery capacity.
- **Customer Reorder Behavior & Cycles:** Measure product reorder propensity and inter-order intervals to time replenishment campaigns.
- **Cross-Selling Strategy:** Uncover high-frequency product pairs using market basket co-occurrence analysis.

---

## Key Business Insights
- **High Habitual Retention:** Across 3M+ total orders and 206K unique customers, **58.97%** of all purchased items are reorders, demonstrating strong recurring grocery habits.
- **Peak Ordering Windows:** Order volume surges between **10:00 AM and 4:00 PM**, with weekly traffic peaking on **Days 0 and 1 (Sunday–Monday)**—ideal windows for targeted promotions and inventory restocking.
- **Core Loyalty Categories:** **Produce** and **Dairy & Eggs** account for the highest volume of repeat purchases, acting as primary retention drivers compared to non-perishable aisles.
- **Cross-Selling & Basket Affinity:** Market basket pair analysis reveals strong co-purchase clusters anchored by organic staples (*Bag of Organic Bananas*, *Organic Baby Spinach*, *Organic Hass Avocado*, and *Organic Strawberries*), providing actionable opportunities for bundle recommendations.

---

## Tech Stack & Architecture
- **Database & Querying:** Microsoft SQL Server (T-SQL), SSMS — CTEs, Window Functions (`DENSE_RANK`, `LAG`), Self-Joins, Aggregations.
- **Data Modeling & Validation:** 6 modular SQL `VIEW` layers (`vw_kpi_summary`, `vw_order_timing`, `vw_department_aisle`, `vw_market_basket_pairs`, `vw_reorder_cycle`, `vw_customer_segments`) + Pareto distribution validation in Excel / Google Sheets.
- **Visualization:** Power BI Desktop (`.pbix` decoupled semantic model) & Google Looker Studio.

```text
Raw CSVs (32.4M Rows) ──▶ MS SQL Server (10 Analytical Queries) ──▶ 6 Modular SQL Views ──▶ Power BI & Looker Studio
```

---

## Repository Structure
- `sql_views/` — T-SQL scripts for the 6 modular analytical views
- `Instacart_Analytics.pbix` — Interactive Power BI Desktop report file
- `docs/powerbi_dashboard.png` — Power BI executive dashboard preview
- `docs/dashboard_preview.png` — Looker Studio dashboard preview
