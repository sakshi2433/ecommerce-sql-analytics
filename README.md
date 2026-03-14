# E-Commerce SQL Analytics

An end-to-end SQL analytics case study on e-commerce transactional data. Uses advanced PostgreSQL features — window functions, CTEs, and aggregations — to answer real business questions around revenue, customer behaviour, and retention.

---

## What this project answers

| Business Question | Technique |
|---|---|
| Which customers are most valuable? | RFM segmentation (Recency, Frequency, Monetary) |
| How well do we retain customers over time? | Cohort retention analysis |
| What is each customer worth long-term? | Customer Lifetime Value (CLV) |
| How is revenue trending month over month? | MoM growth with window functions |
| Which products and categories drive revenue? | Revenue breakdown with ranking |

---

## Key SQL concepts used

- **CTEs** — modular, readable query structure across all analyses
- **Window functions** — `ROW_NUMBER`, `RANK`, `LAG`, `SUM OVER`, `COUNT OVER`
- **Cohort analysis** — grouping customers by first purchase month and tracking retention
- **RFM scoring** — multi-dimensional customer segmentation using percentile ranking
- **Aggregations** — grouped revenue, order counts, and average order value

---

## Project structure

```
ecommerce-sql-analytics/
├── queries/
│   ├── revenue_analysis.sql       # MoM growth, category breakdown
│   ├── cohort_retention.sql       # Cohort table + retention rates
│   ├── clv_analysis.sql           # Customer lifetime value
│   ├── rfm_segmentation.sql       # RFM scoring + customer segments
│   └── product_performance.sql    # Top products, return rates
├── data/
│   └── schema.sql                 # Table definitions and sample data
├── insights/
│   └── findings.md                # Key findings and business recommendations
└── README.md
```

---

## Sample insight

After RFM segmentation, ~18% of customers (Champions + Loyal segments) accounted for over 60% of total revenue — a classic Pareto pattern. These customers also had significantly lower churn risk based on recency scores.

---

## How to run

1. Set up a PostgreSQL database (v13+)
2. Run `data/schema.sql` to create tables and load sample data
3. Execute any query file in `queries/` in your SQL client or `psql`

```bash
psql -U your_user -d your_db -f data/schema.sql
psql -U your_user -d your_db -f queries/rfm_segmentation.sql
```

---

## Tech stack

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=flat&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-blue?style=flat)

---

## About

Built as a portfolio project to demonstrate SQL depth beyond basic SELECT queries. Focus was on writing production-quality, well-commented SQL that a data team could actually use.

> **Author:** Sakshi · [GitHub](https://github.com/sakshi2433) · [Email](mailto:sakshi240905@gmail.com)
