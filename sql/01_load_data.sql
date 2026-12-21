-- ============================================================
-- 01_load_data.sql —— 导入 CSV 数据（需先把数据 copy 进容器 /tmp/data/）
-- 关键：FORCE_NULL 把空字符串转成 NULL，避免时间/坐标列导入报错
-- ============================================================

-- 1. 客户
COPY olist_customers FROM '/tmp/data/olist_customers_dataset.csv'
WITH (FORMAT CSV, HEADER true);

-- 2. 订单（部分订单的 审批/配送 时间可能为空）
COPY olist_orders FROM '/tmp/data/olist_orders_dataset.csv'
WITH (FORMAT CSV, HEADER true,
      FORCE_NULL (order_approved_at, order_delivered_carrier_date, order_delivered_customer_date));

-- 3. 订单商品
COPY olist_order_items FROM '/tmp/data/olist_order_items_dataset.csv'
WITH (FORMAT CSV, HEADER true, FORCE_NULL (shipping_limit_date));

-- 4. 支付
COPY olist_order_payments FROM '/tmp/data/olist_order_payments_dataset.csv'
WITH (FORMAT CSV, HEADER true);

-- 5. 评价（评论文本可能含换行/引号，标准 CSV 已处理）
COPY olist_order_reviews FROM '/tmp/data/olist_order_reviews_dataset.csv'
WITH (FORMAT CSV, HEADER true, FORCE_NULL (review_creation_date, review_answer_timestamp));

-- 6. 商品
COPY olist_products FROM '/tmp/data/olist_products_dataset.csv'
WITH (FORMAT CSV, HEADER true);

-- 7. 卖家
COPY olist_sellers FROM '/tmp/data/olist_sellers_dataset.csv'
WITH (FORMAT CSV, HEADER true);

-- 8. 地理位置（部分坐标为空）
COPY olist_geolocation FROM '/tmp/data/olist_geolocation_dataset.csv'
WITH (FORMAT CSV, HEADER true, FORCE_NULL (geolocation_lat, geolocation_lng));

-- 9. 品类翻译
COPY product_category_name_translation FROM '/tmp/data/product_category_name_translation.csv'
WITH (FORMAT CSV, HEADER true);

-- ============================================================
-- 验证：各表行数（对照预期行数确认导入成功）
-- ============================================================
SELECT 'customers' AS tbl, COUNT(*) AS rows FROM olist_customers
UNION ALL SELECT 'orders', COUNT(*) FROM olist_orders
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM olist_order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM olist_order_reviews
UNION ALL SELECT 'products', COUNT(*) FROM olist_products
UNION ALL SELECT 'sellers', COUNT(*) FROM olist_sellers
UNION ALL SELECT 'geolocation', COUNT(*) FROM olist_geolocation
UNION ALL SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;
