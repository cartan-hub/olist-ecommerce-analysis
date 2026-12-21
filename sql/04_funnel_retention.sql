-- ============================================================
-- 04_funnel_retention.sql —— 复购漏斗 + 留存分析
-- 业务问题：用户买了第 1 次之后，有多少会买第 2 次、第 3 次？
--          首购后的留存曲线是怎样的？
-- ============================================================

-- 1. 购买频次分布：多少用户只买 1 次、买 2 次、3 次以上？
WITH order_count AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_cnt
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    order_cnt,
    COUNT(*) AS user_cnt,
    ROUND((100.0 * COUNT(*) / SUM(COUNT(*)) OVER ())::numeric, 2) AS pct
FROM order_count
GROUP BY order_cnt
ORDER BY order_cnt;

-- 2. 复购漏斗：首购 → 复购 → 三购，算每步转化率
WITH order_count AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_cnt
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    SUM(CASE WHEN order_cnt >= 1 THEN 1 ELSE 0 END) AS bought_once,
    SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END) AS bought_twice,
    SUM(CASE WHEN order_cnt >= 3 THEN 1 ELSE 0 END) AS bought_three_plus,
    ROUND((100.0 * SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END)
           / NULLIF(SUM(CASE WHEN order_cnt >= 1 THEN 1 ELSE 0 END), 0))::numeric, 2) AS repurchase_rate_pct
FROM order_count;

-- 3. 留存曲线：首购后第 N 个月，还有多少用户仍在购买
WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_order_dt
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
total_users AS (
    SELECT COUNT(*) AS n FROM first_purchase
),
retained AS (
    SELECT
        fp.customer_unique_id,
        (DATE_PART('year', o.order_purchase_timestamp)::int * 12 + DATE_PART('month', o.order_purchase_timestamp)::int)
        - (DATE_PART('year', fp.first_order_dt)::int * 12 + DATE_PART('month', fp.first_order_dt)::int) AS month_diff
    FROM first_purchase fp
    JOIN olist_customers c ON c.customer_unique_id = fp.customer_unique_id
    JOIN olist_orders o      ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT
    month_diff,
    COUNT(DISTINCT customer_unique_id)                 AS retained_users,
    (SELECT n FROM total_users)                        AS total_users,
    ROUND((100.0 * COUNT(DISTINCT customer_unique_id)
           / (SELECT n FROM total_users))::numeric, 2) AS retention_rate_pct
FROM retained
GROUP BY month_diff
ORDER BY month_diff;
