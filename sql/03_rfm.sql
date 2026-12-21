-- ============================================================
-- 03_rfm.sql —— RFM 用户分层（用户价值分群）
-- R(Recency)最近一次购买距今多少天，F(Frequency)累计购买次数，M(Monetary)累计消费
-- 用 NTILE 把 R/F/M 各切成 4 档，组合成用户价值分层
-- ============================================================

-- 1. 抽样看每个用户的分值（把 LIMIT 改大可看更多）
WITH max_date AS (
    SELECT MAX(order_purchase_timestamp) AS max_dt FROM olist_orders
),
rfm AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp)          AS last_order,
        COUNT(DISTINCT o.order_id)               AS freq,
        SUM(oi.price + oi.freight_value)         AS monetary
    FROM olist_customers c
    JOIN olist_orders o      ON c.customer_id = o.customer_id
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scored AS (
    SELECT
        r.customer_unique_id,
        md.max_dt::date - r.last_order::date AS recency_days,
        r.freq,
        r.monetary,
        -- R 越小越好（最近买过），所以降序切分：天数最小的落到第 4 档
        NTILE(4) OVER (ORDER BY (md.max_dt::date - r.last_order::date) DESC) AS r_score,
        NTILE(4) OVER (ORDER BY r.freq)      AS f_score,
        NTILE(4) OVER (ORDER BY r.monetary)  AS m_score
    FROM rfm r
    CROSS JOIN max_date md
)
SELECT
    customer_unique_id,
    recency_days,
    freq,
    ROUND(monetary::numeric, 2) AS monetary,
    r_score, f_score, m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 THEN '核心价值用户'
        WHEN r_score >= 3 AND f_score >= 3 THEN '活跃用户'
        WHEN r_score <= 2 AND f_score >= 4 THEN '高价值流失预警'
        WHEN r_score <= 2 AND f_score <= 2 THEN '流失用户'
        ELSE '一般用户'
    END AS user_tier
FROM scored
ORDER BY r_score DESC, f_score DESC, m_score DESC
LIMIT 30;

-- 2. 各价值分层汇总：用户数占比 + 消费金额贡献（二八法则验证）
WITH max_date AS (
    SELECT MAX(order_purchase_timestamp) AS max_dt FROM olist_orders
),
rfm AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp)          AS last_order,
        COUNT(DISTINCT o.order_id)               AS freq,
        SUM(oi.price + oi.freight_value)         AS monetary
    FROM olist_customers c
    JOIN olist_orders o      ON c.customer_id = o.customer_id
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scored AS (
    SELECT
        r.customer_unique_id,
        r.freq,
        r.monetary,
        NTILE(4) OVER (ORDER BY (md.max_dt::date - r.last_order::date) DESC) AS r_score,
        NTILE(4) OVER (ORDER BY r.freq)      AS f_score,
        NTILE(4) OVER (ORDER BY r.monetary)  AS m_score
    FROM rfm r
    CROSS JOIN max_date md
),
tiered AS (
    SELECT
        customer_unique_id, monetary,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 THEN '核心价值用户'
            WHEN r_score >= 3 AND f_score >= 3 THEN '活跃用户'
            WHEN r_score <= 2 AND f_score >= 4 THEN '高价值流失预警'
            WHEN r_score <= 2 AND f_score <= 2 THEN '流失用户'
            ELSE '一般用户'
        END AS user_tier
    FROM scored
)
SELECT
    user_tier,
    COUNT(*)                                          AS user_cnt,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS user_pct,
    ROUND(SUM(monetary)::numeric, 2)                   AS total_contribution,
    ROUND((100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER ())::numeric, 2) AS contribution_pct
FROM tiered
GROUP BY user_tier
ORDER BY user_cnt DESC;
