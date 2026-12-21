-- ============================================================
-- 05_category_geo.sql —— 品类 + 地区 + 配送分析
-- 业务问题：哪些品类贡献最大？订单集中在哪些地区？配送要多久？
-- ============================================================

-- 1. 品类 GMV 排名 TOP 10
SELECT
    pt.product_category_name_english AS category,
    COUNT(DISTINCT oi.order_id)       AS order_cnt,
    ROUND(SUM(oi.price)::numeric, 2)  AS gmv
FROM olist_order_items oi
JOIN olist_products p ON oi.product_id = p.product_id
JOIN product_category_name_translation pt ON p.product_category_name = pt.product_category_name
JOIN olist_orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY pt.product_category_name_english
ORDER BY gmv DESC
LIMIT 10;

-- 2. 订单最多的州 TOP 10
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id)      AS order_cnt,
    ROUND(SUM(oi.price)::numeric, 2) AS gmv
FROM olist_orders o
JOIN olist_customers c  ON o.customer_id = c.customer_id
JOIN olist_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY order_cnt DESC
LIMIT 10;

-- 3. 平均配送时长（下单 → 送达，单位：天）
SELECT
    ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0)::numeric, 1) AS avg_delivery_days
FROM olist_orders o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
