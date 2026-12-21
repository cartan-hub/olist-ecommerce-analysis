# Olist E-commerce Data Analysis Report

## 1. Project Overview

This project performs end-to-end data analysis on the public transaction dataset of Olist, a Brazilian e-commerce platform. It uses PostgreSQL for 8 SQL analysis modules, Python (numpy + scipy) for an A/B hypothesis test, and ECharts for an interactive dashboard. The core conclusion: **the repurchase rate is only 3%, so growth relies on new-customer acquisition rather than repeat purchase**.

## 2. Data Description

- **Source**: Kaggle — Olist Brazilian E-commerce (public dataset)
- **Scale**: 9 tables, Sep 2016 – Aug 2018, 99,441 orders, ~93,000 unique customers
- **Currency**: Brazilian Real (BRL)

| Table | Content | Rows |
|-------|---------|------|
| olist_orders | Orders | 99,441 |
| olist_customers | Customers | 99,441 |
| olist_order_items | Order items | 112,650 |
| olist_order_payments | Payments | 103,886 |
| olist_order_reviews | Reviews | 99,224 |
| olist_products | Products | 32,951 |
| olist_sellers | Sellers | 3,095 |
| olist_geolocation | Geolocation | 1,000,163 |
| product_category_translation | Category translation | 71 |

## 3. Methodology

- **8-module SQL analysis** (PostgreSQL; multi-table JOIN, window functions, CTE):
  GMV trend, order status, RFM segmentation, repurchase funnel, retention, category, region, delivery time
- **A/B test** (Python + scipy): two-proportion z-test on whether a repurchase coupon significantly lifts repurchase rate
- **Visualization**: ECharts interactive dashboard (4 KPI cards + 6 charts)

## 4. Key Findings

### Finding 1: Only 3% repurchase rate

97% of users buy only once; the first-to-repeat conversion rate is only **3.00%**. The retention curve drops from 100% to **0.45%** in month 1 — a cliff-edge churn. This is cross-validated by RFM segmentation, repurchase funnel, and retention curve.

| Purchase times | User % |
|----------------|--------|
| Once | 97.00% |
| Twice | 2.76% |
| 3+ | 0.24% |

### Finding 2: Revenue not concentrated

RFM analysis shows "Regular + Churned" users exceed 62%, while "Core value" users are only 6.32% and contribute 7.11% of revenue — no typical 80/20 concentration, indicating a lack of loyal customers.

| Tier | User % | Revenue % |
|------|--------|-----------|
| Regular | 37.50% | 36.34% |
| Churned | 25.09% | 24.46% |
| Active | 18.77% | 19.13% |
| High-value at risk | 12.32% | 12.95% |
| Core value | 6.32% | 7.11% |

### Finding 3: Healthy fulfillment, steady growth

Order delivery rate is **97.02%** (strong fulfillment); GMV grew from nearly zero in 2016 to ~R$1M per month in 2018, with a stable average order value of ~R$160.

### Finding 4: Concentrated categories and regions

Top categories are health & beauty (R$1.23M) and watches & gifts (R$1.17M); São Paulo state (SP) dominates with 40K orders — over 3× the runner-up Rio — with orders concentrated in southeastern Brazil.

### Finding 5: Slow delivery

Average delivery time is **12.6 days**; the slow logistics experience is likely one reason for the low repurchase rate.

## 5. A/B Test

- **Scenario**: give first-time buyers a repurchase coupon; test whether it significantly lifts repurchase rate
- **Method**: two-proportion z-test (H0: no difference; H1: difference)
- **Result**: control 3% vs treatment 4.5%, z = 7.62, p < 0.05 → **significant, recommend launch**
- **Note**: for the same 1.5-point lift, smaller samples are less likely to detect it (statistical power)

## 6. Recommendations

1. **Boost repurchase**: build a membership program, offer repurchase coupons, run email/push recall campaigns to lift the 3% repurchase rate
2. **Optimize delivery**: shorten the 12.6-day delivery time to improve experience and drive repeat purchase
3. **Focus on high-AOV categories**: invest in health & beauty, watches & gifts
4. **Regional expansion**: seek penetration beyond São Paulo into the rest of the southeast and the north

## 7. Conclusion

Olist is growing steadily with healthy fulfillment (97% delivered), but its growth is driven by acquisition, not retention — repurchase rate is only 3%, retention drops off a cliff, and revenue is not concentrated among core users. The biggest growth lever is **lifting repurchase rate and customer lifetime value (LTV)**.

*Tools: PostgreSQL · Python (numpy/scipy) · ECharts*
