-- ============================================================
-- 00_init_tables.sql —— 建表（Olist 电商数据集，9 张表）
-- 字段类型：ID/名称用 TEXT，时间用 TIMESTAMP，金额/坐标用 DOUBLE PRECISION
-- 注意：products 表原数据字段名有拼写错误（lenght 少个 t），此处保留原样以匹配 CSV
-- ============================================================

-- 1. 客户表
DROP TABLE IF EXISTS olist_customers CASCADE;
CREATE TABLE olist_customers (
    customer_id              TEXT PRIMARY KEY,
    customer_unique_id       TEXT,
    customer_zip_code_prefix TEXT,
    customer_city            TEXT,
    customer_state           TEXT
);

-- 2. 订单主表
DROP TABLE IF EXISTS olist_orders CASCADE;
CREATE TABLE olist_orders (
    order_id                       TEXT PRIMARY KEY,
    customer_id                    TEXT,
    order_status                   TEXT,
    order_purchase_timestamp       TIMESTAMP,
    order_approved_at              TIMESTAMP,
    order_delivered_carrier_date   TIMESTAMP,
    order_delivered_customer_date  TIMESTAMP,
    order_estimated_delivery_date  TIMESTAMP
);

-- 3. 订单商品明细
DROP TABLE IF EXISTS olist_order_items CASCADE;
CREATE TABLE olist_order_items (
    order_id            TEXT,
    order_item_id       INTEGER,
    product_id          TEXT,
    seller_id           TEXT,
    shipping_limit_date TIMESTAMP,
    price               DOUBLE PRECISION,
    freight_value       DOUBLE PRECISION
);

-- 4. 支付表
DROP TABLE IF EXISTS olist_order_payments CASCADE;
CREATE TABLE olist_order_payments (
    order_id             TEXT,
    payment_sequential   INTEGER,
    payment_type         TEXT,
    payment_installments INTEGER,
    payment_value        DOUBLE PRECISION
);

-- 5. 评价表
DROP TABLE IF EXISTS olist_order_reviews CASCADE;
CREATE TABLE olist_order_reviews (
    review_id               TEXT,
    order_id                TEXT,
    review_score            INTEGER,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- 6. 商品表
DROP TABLE IF EXISTS olist_products CASCADE;
CREATE TABLE olist_products (
    product_id                 TEXT PRIMARY KEY,
    product_category_name      TEXT,
    product_name_lenght        INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty         INTEGER,
    product_weight_g           INTEGER,
    product_length_cm          DOUBLE PRECISION,
    product_height_cm          DOUBLE PRECISION,
    product_width_cm           DOUBLE PRECISION
);

-- 7. 卖家表
DROP TABLE IF EXISTS olist_sellers CASCADE;
CREATE TABLE olist_sellers (
    seller_id              TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city            TEXT,
    seller_state           TEXT
);

-- 8. 地理位置表
DROP TABLE IF EXISTS olist_geolocation CASCADE;
CREATE TABLE olist_geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat             DOUBLE PRECISION,
    geolocation_lng             DOUBLE PRECISION,
    geolocation_city            TEXT,
    geolocation_state           TEXT
);

-- 9. 品类名翻译表
DROP TABLE IF EXISTS product_category_name_translation CASCADE;
CREATE TABLE product_category_name_translation (
    product_category_name         TEXT,
    product_category_name_english TEXT
);
