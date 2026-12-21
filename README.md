# Olist E-commerce Data Analysis

An end-to-end data analysis project on the **Olist Brazilian E-commerce** dataset
(~100K orders) using **PostgreSQL + Python + ECharts**, from data ingestion to an
interactive dashboard, with the key finding that **the repurchase rate is only 3%**.

## ✨ Highlights

- **8 SQL analysis modules** in PostgreSQL (multi-table JOIN, window functions, CTE)
- **A/B test** in Python (two-proportion z-test) on repurchase coupons
- **Interactive ECharts dashboard** (4 KPI cards + 6 charts, dark/light themes)
- **Analysis report** with business recommendations

## 🔑 Key Findings

- **Only 3% repurchase rate** — 97% of users buy once; retention drops from 100% to 0.45% in month 1.
- **Revenue not concentrated** — "Core value" users are 6.3% and contribute only 7.1% of revenue.
- **Healthy fulfillment** — 97% delivered; GMV grows steadily from ~0 to ~R$1M/month.
- **Concentrated categories & regions** — health/beauty and watches lead; São Paulo dominates.
- **Slow delivery** — 12.6 days on average, a likely cause of low repurchase.

## 🧰 Tech Stack

| Layer | Technology |
|-------|-----------|
| Database | PostgreSQL 15 (Docker) |
| SQL analysis | 8 modules: GMV / order status / RFM / funnel / retention / category / region / delivery |
| A/B testing | Python · numpy · scipy (two-proportion z-test) |
| Visualization | ECharts 5.5 |
| Report | Markdown |

## 📊 Data

### Overview

The dataset is the **Olist Brazilian E-commerce** public dataset — real transaction
data from Olist, one of Brazil's largest e-commerce marketplaces. It covers the full
purchase lifecycle: orders, customers, sellers, products, payments, and reviews.

### Source & Download

- **Official (Kaggle)**: [olistbr/brazilian-ecommerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
  ```bash
  kaggle datasets download -d olistbr/brazilian-ecommerce -p data --unzip
  ```
- **GitHub mirror (no login required)**: [selinolgun/Exploratory-Data-Analysis-on-E-Commerce-Data](https://github.com/selinolgun/Exploratory-Data-Analysis-on-E-Commerce-Data)
  ```bash
  git clone https://github.com/selinolgun/Exploratory-Data-Analysis-on-E-Commerce-Data.git data
  ```

### Scale

- 9 tables, Sep 2016 – Aug 2018, **99,441 orders**, ~93K unique customers
- Currency: Brazilian Real (BRL)

### Schema (9 tables)

| Table | Content |
|-------|---------|
| olist_orders | Order master (status, purchase/delivery timestamps) |
| olist_customers | Customers (city, state, zip prefix) |
| olist_order_items | Order line items (price, freight) |
| olist_order_payments | Payments (type, installments, value) |
| olist_order_reviews | Reviews (score, comments) |
| olist_products | Products (category, weight, dimensions) |
| olist_sellers | Sellers (city, state, zip prefix) |
| olist_geolocation | Zip-code prefix → latitude/longitude |
| product_category_name_translation | Category name English translation |

## 📈 Dashboard

![Olist e-commerce dashboard](dashboard/screenshot.png)

**Live demo**: [https://cartan-hub.github.io/olist-ecommerce-analysis/](https://cartan-hub.github.io/olist-ecommerce-analysis/)

Open [`dashboard/dashboard.html`](dashboard/dashboard.html) in any browser (self-contained,
loads ECharts from CDN). Includes 4 KPI cards plus 6 charts: GMV trend, category/state top 10,
RFM segmentation, retention curve, and order status.

## 📁 Project Structure

```
.
├── data/                   # raw CSVs (git-ignored, ~120 MB)
├── sql/                    # 00_init_tables, 01_load_data, 02~05 analysis
├── ab_test.py              # A/B test (hypothesis testing)
├── export_for_tableau.py   # export 6 result sets → CSV
├── dashboard_data/         # 6 exported CSVs (dashboard input)
├── dashboard/              # dashboard.html + template + build script
├── report/                 # analysis_report.md
└── notebooks/              # reserved for Jupyter notebooks
```

## 🚀 Quick Start

```bash
# 1. Start PostgreSQL
docker run -d --name olist-postgres -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=olist -p 5432:5432 postgres:15

# 2. Download data into data/, copy into container, then create tables + load
docker cp data olist-postgres:/tmp/data
docker cp sql/00_init_tables.sql olist-postgres:/tmp/
docker exec olist-postgres psql -U postgres -d olist -f /tmp/00_init_tables.sql
# ... (see sql/01_load_data.sql and sql/02~05 analysis scripts)

# 3. Run A/B test
python ab_test.py

# 4. Export + build dashboard
python export_for_tableau.py
cd dashboard && python build_dashboard.py   # then open dashboard/dashboard.html
```

## 📄 Report

The full analysis report is in [`report/analysis_report.md`](report/analysis_report.md).

## License

MIT — data © Olist, used for educational purposes.
