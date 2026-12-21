-- ============================================================
-- 02_overview.sql —— 整体经营概况
-- 业务问题：平台整体生意如何？订单状态分布？GMV/订单量趋势？
-- ============================================================

-- 1. 订单状态分布：多少单真正送达、多少被取消/流失
SELECT
    order_status,
    COUNT(*) AS cnt,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM olist_orders
GROUP BY order_status
ORDER BY cnt DESC;

-- 2. 月度 GMV、订单量、客单价趋势（只统计已送达订单）
--    注意：先按「订单」汇总金额，再按月聚合，客单价才是真实的「每单金额」
WITH order_value AS (
    SELECT
        o.order_id,
        TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS month,
        SUM(oi.price + oi.freight_value) AS order_total
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id, o.order_purchase_timestamp
)
SELECT
    month,
    COUNT(*)                                   AS order_cnt,
    ROUND(SUM(order_total)::numeric, 2)        AS gmv,
    ROUND(AVG(order_total)::numeric, 2)        AS avg_order_value
FROM order_value
GROUP BY month
ORDER BY month;
