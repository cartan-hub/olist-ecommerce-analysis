# Olist E-commerce Data Analysis

An end-to-end data analysis project on the **Olist Brazilian E-commerce** dataset
(~100K orders) using **PostgreSQL + Python + ECharts**, from data ingestion to an
interactive dashboard, with the key finding that **the repurchase rate is only 3%**.

## ✨ Highlights

- **8 SQL analysis modules** in PostgreSQL (multi-table JOIN, window functions, CTE)
- **A/B test** in Python (two-proportion z-test) on repurchase coupons
- **Interactive ECharts dashboard** (4 KPI cards + 6 charts, dark/light themes)
- **Bilingual analysis report** (中文 / English) with business recommendations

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
| Report | Markdown (bilingual 中英) |

## 📊 Data

- **Source**: [Olist Brazilian E-commerce (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Scale**: 9 tables, Sep 2016 – Aug 2018, 99,441 orders, ~93K customers
- **Currency**: Brazilian Real (BRL)

## 📈 Dashboard

Open [`dashboard/dashboard.html`](dashboard/dashboard.html) in any browser (self-contained,
loads ECharts from CDN). Includes GMV trend, category/state top 10, RFM segmentation,
retention curve, and order status, plus 4 KPI cards.

## 📁 Project Structure

```
.
├── data/                   # raw CSVs (git-ignored, ~120 MB)
├── sql/                    # 00_init_tables, 01_load_data, 02~05 analysis
├── ab_test.py              # A/B test (hypothesis testing)
├── export_for_tableau.py   # export 6 result sets → CSV
├── dashboard_data/         # 6 exported CSVs (dashboard input)
├── dashboard/              # dashboard.html + template + build script
├── report/                 # analysis_report.md (bilingual)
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

The full bilingual (中文/English) analysis report is in [`report/analysis_report.md`](report/analysis_report.md).

## License

MIT — data © Olist, used for educational purposes.
