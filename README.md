# Instacart Market Basket & Customer Retention Analysis (T-SQL & BI)

End-to-end exploratory data analysis, relational modeling, and business intelligence dashboard built on **32.4M+ Instacart grocery order records**. The project transforms raw transactional logs into an optimized T-SQL analytical `VIEW` layer and an interactive executive dashboard.

🔗 **Live Interactive Dashboard:** [View on Looker Studio](https://lookerstudio.google.com/reporting/91478fe1-0619-4d30-8f62-4376190801de)

![Instacart Executive Dashboard](docs/dashboard_preview.png)

---

## Business Objectives
- **Assortment & Pareto Optimization:** Identify core revenue-driving departments and aisles across 32.43M product sales.
- **Peak Demand & Logistics Planning:** Map order volume across days of the week and hours of the day to optimize delivery capacity.
- **Customer Retention & Reorder Cycles:** Measure customer reorder propensity and inter-order intervals to time retention campaigns.
- **Cross-Selling Strategy:** Uncover high-frequency product pairs using market basket co-occurrence analysis.

---

## Tech Stack & Architecture
- **Database & Querying:** Microsoft SQL Server (T-SQL), SSMS — CTEs, Window Functions (`DENSE_RANK`, `LAG`), Self-Joins, Aggregations.
- **Data Modeling & Validation:** 6 modular SQL `VIEW` layers (`instacart_db`) + Pareto distribution validation in Excel / Google Sheets.
- **Visualization:** Google Looker Studio (connected to pre-aggregated SQL views).

```text
Raw CSVs (32.4M Rows) ──▶ MS SQL Server (10 Analytical Queries) ──▶ 6 Modular SQL Views ──▶ Looker Studio Dashboard
