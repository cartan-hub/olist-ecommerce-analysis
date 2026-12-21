# Olist 电商数据分析报告
# Olist E-commerce Data Analysis Report

---

## 1. 项目概述 | Project Overview

**中文：**
本项目对巴西电商平台 Olist 的公开交易数据进行了端到端的数据分析。使用 PostgreSQL 完成 8 个模块的 SQL 分析，使用 Python（numpy + scipy）完成 A/B 假设检验，并使用 ECharts 搭建交互式可视化大屏。核心结论：**平台复购率仅 3%，增长高度依赖新客获取，而非老客复购**。

**English:**
This project performs end-to-end data analysis on the public transaction dataset of Olist, a Brazilian e-commerce platform. It uses PostgreSQL for 8 SQL analysis modules, Python (numpy + scipy) for an A/B hypothesis test, and ECharts for an interactive dashboard. The core conclusion: **the repurchase rate is only 3%, so growth relies on new-customer acquisition rather than repeat purchase**.

---

## 2. 数据说明 | Data Description

**中文：**
- **来源**：Kaggle — Olist Brazilian E-commerce（公开数据集）
- **规模**：9 张表，覆盖 2016.09 – 2018.08，共 99,441 笔订单、约 9.3 万名独立用户
- **金额单位**：巴西雷亚尔（BRL）

**English:**
- **Source**: Kaggle — Olist Brazilian E-commerce (public dataset)
- **Scale**: 9 tables, Sep 2016 – Aug 2018, 99,441 orders, ~93,000 unique customers
- **Currency**: Brazilian Real (BRL)

| 表 Table | 内容 Content | 行数 Rows |
|-----------|-------------|-----------|
| olist_orders | 订单 Orders | 99,441 |
| olist_customers | 客户 Customers | 99,441 |
| olist_order_items | 订单明细 Order items | 112,650 |
| olist_order_payments | 支付 Payments | 103,886 |
| olist_order_reviews | 评价 Reviews | 99,224 |
| olist_products | 商品 Products | 32,951 |
| olist_sellers | 卖家 Sellers | 3,095 |
| olist_geolocation | 地理位置 Geolocation | 1,000,163 |
| product_category_translation | 品类翻译 Category translation | 71 |

---

## 3. 分析方法 | Methodology

**中文：**
- **SQL 八模块分析**（PostgreSQL，多表 JOIN + 窗口函数 + CTE）：
  1. GMV/订单趋势　2. 订单状态分布　3. RFM 用户分层　4. 复购漏斗　5. 留存曲线　6. 品类分析　7. 地区分析　8. 配送时效
- **A/B 测试**（Python + scipy）：two-proportion z 检验，判断「复购优惠券」是否显著提升复购率
- **可视化**：ECharts 交互式大屏（4 KPI 卡 + 6 图）

**English:**
- **8-module SQL analysis** (PostgreSQL; multi-table JOIN, window functions, CTE):
  GMV trend, order status, RFM segmentation, repurchase funnel, retention, category, region, delivery time
- **A/B test** (Python + scipy): two-proportion z-test on whether a repurchase coupon significantly lifts repurchase rate
- **Visualization**: ECharts interactive dashboard (4 KPI cards + 6 charts)

---

## 4. 核心发现 | Key Findings

### 发现 1：复购率仅 3%，增长靠拉新不靠复购 | Only 3% repurchase rate

**中文：** 97% 的用户只购买一次；首购 → 复购的转化率仅 **3.00%**。留存曲线在第 1 个月即从 100% 骤降至 **0.45%**，呈断崖式流失。这由 RFM 分层、复购漏斗、留存曲线三套分析交叉验证。

**English:** 97% of users buy only once; the first-to-repeat conversion rate is only **3.00%**. The retention curve drops from 100% to **0.45%** in month 1 — a cliff-edge churn. This is cross-validated by RFM segmentation, repurchase funnel, and retention curve.

| 购买次数 Purchase times | 用户占比 User % |
|------------------------|----------------|
| 1 次 Once | 97.00% |
| 2 次 Twice | 2.76% |
| 3 次以上 3+ | 0.24% |

### 发现 2：收入不集中，缺乏高价值核心用户 | Revenue not concentrated

**中文：** RFM 分析显示，「一般用户 + 流失用户」占比超 62%，而「核心价值用户」仅占 6.32%、贡献 7.11% 的收入 —— 不存在典型的「二八效应」，说明平台缺少高忠诚度客群。

**English:** RFM analysis shows "Regular + Churned" users exceed 62%, while "Core value" users are only 6.32% and contribute 7.11% of revenue — no typical 80/20 concentration, indicating a lack of loyal customers.

| 用户分层 Tier | 用户占比 User % | 收入贡献 Revenue % |
|--------------|----------------|-------------------|
| 一般用户 Regular | 37.50% | 36.34% |
| 流失用户 Churned | 25.09% | 24.46% |
| 活跃用户 Active | 18.77% | 19.13% |
| 高价值流失预警 High-value at risk | 12.32% | 12.95% |
| 核心价值用户 Core value | 6.32% | 7.11% |

### 发现 3：履约健康，GMV 持续增长 | Healthy fulfillment, steady growth

**中文：** 订单送达率 **97.02%**（履约能力强）；GMV 从 2016 年几乎为零增长到 2018 年月均约 100 万雷亚尔，客单价稳定在约 160 雷亚尔。

**English:** Order delivery rate is **97.02%** (strong fulfillment); GMV grew from nearly zero in 2016 to ~R$1M per month in 2018, with a stable average order value of ~R$160.

### 发现 4：品类与地区高度集中 | Concentrated categories and regions

**中文：** 品类上，健康美容（R$123 万）、手表礼品（R$117 万）为头部；地区上，圣保罗州（SP）一家独大（4 万单，是第二名里约的 3 倍多），订单集中在巴西东南部。

**English:** Top categories are health & beauty (R$1.23M) and watches & gifts (R$1.17M); São Paulo state (SP) dominates with 40K orders — over 3× the runner-up Rio — with orders concentrated in southeastern Brazil.

### 发现 5：配送偏慢，可能是复购低的诱因 | Slow delivery

**中文：** 平均配送时长 **12.6 天**，偏慢的物流体验可能是复购率低的原因之一。

**English:** Average delivery time is **12.6 days**; the slow logistics experience is likely one reason for the low repurchase rate.

---

## 5. A/B 测试 | A/B Test

**中文：**
- **场景**：给首购用户发「复购优惠券」，检验能否显著提升复购率
- **方法**：two-proportion z 检验（H0: 两组复购率无差异；H1: 有差异）
- **结果**：对照组 3% vs 实验组 4.5%，z = 7.62，p < 0.05 → **显著提升，建议上线**
- **补充**：同样 1.5 个百分点的提升，样本量越小越难检出（统计功效问题）

**English:**
- **Scenario**: give first-time buyers a repurchase coupon; test whether it significantly lifts repurchase rate
- **Method**: two-proportion z-test (H0: no difference; H1: difference)
- **Result**: control 3% vs treatment 4.5%, z = 7.62, p < 0.05 → **significant, recommend launch**
- **Note**: for the same 1.5-point lift, smaller samples are less likely to detect it (statistical power)

---

## 6. 业务建议 | Recommendations

**中文：**
1. **提升复购**：建立会员体系、发放复购优惠券、邮件/推送召回，把复购率从 3% 往上提
2. **优化配送**：缩短 12.6 天的配送时长，改善用户体验以促进复购
3. **重点运营高客单价品类**：健康美容、手表礼品等高客单价品类值得投入
4. **地区扩张**：在圣保罗以外的东南部及北部地区寻找渗透机会

**English:**
1. **Boost repurchase**: build a membership program, offer repurchase coupons, run email/push recall campaigns to lift the 3% repurchase rate
2. **Optimize delivery**: shorten the 12.6-day delivery time to improve experience and drive repeat purchase
3. **Focus on high-AOV categories**: invest in health & beauty, watches & gifts
4. **Regional expansion**: seek penetration beyond São Paulo into the rest of the southeast and the north

---

## 7. 结论 | Conclusion

**中文：**
Olist 平台生意持续增长、履约健康（97% 送达），但增长的本质是「拉新」而非「复购」——复购率仅 3%、留存断崖式下跌、收入不集中于核心用户。最大增长杠杆在于**提升复购率与用户生命周期价值（LTV）**。

**English:**
Olist is growing steadily with healthy fulfillment (97% delivered), but its growth is driven by acquisition, not retention — repurchase rate is only 3%, retention drops off a cliff, and revenue is not concentrated among core users. The biggest growth lever is **lifting repurchase rate and customer lifetime value (LTV)**.

---

*分析工具：PostgreSQL · Python (numpy/scipy) · ECharts*  
*Tools: PostgreSQL · Python (numpy/scipy) · ECharts*
