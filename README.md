# 🛒 E-commerce SQL Analytics Case Study (PostgreSQL)

An end-to-end SQL analytics project on a synthetic e-commerce dataset.  
This case study focuses on business-driven queries for revenue, customers, products, cohorts, and RFM-based segmentation, showcasing strong SQL skills and analytical thinking for a Data Analyst role.

---

## 📌 Project Overview

**Goal:**  
Analyze an online store’s performance using only SQL, and answer key business questions:

- How much revenue are we generating overall and by category/channel?
- Who are our best customers?
- What is our repeat customer rate and customer lifetime value (CLV)?
- How is revenue and customer activity changing month-over-month?
- How well do we retain customers across cohorts?
- Which customer segments are Gold / Silver / Bronze using RFM?

The dataset is synthetic but modeled on realistic e-commerce behavior (orders, products, channels, devices, countries, customer IDs, and revenue).

---

## 🧰 Tech Stack

- **PostgreSQL**
- **pgAdmin 4**
- SQL features:
  - Aggregations
  - GROUP BY / HAVING
  - Window functions (`LAG`, `NTILE`)
  - CTEs (`WITH`)
  - Date functions (`DATE_TRUNC`)
  - Basic segmentation & cohort analysis

---

## 📂 Project Structure

```text
Ecommerce-SQL-Analytics/
│── data/
│   └── ecommerce.csv
│
│── sql/
│   └── analytics_queries.sql
│
└── README.md
