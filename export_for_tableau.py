# ============================================================
# export_for_tableau.py —— 把 6 组分析结果导出成 CSV，供 Tableau 导入
# 用法：python export_for_tableau.py
# 输出：dashboard_data/*.csv
# ============================================================
import subprocess, os

OUT = "dashboard_data"
os.makedirs(OUT, exist_ok=True)

QUERIES = {
    "monthly_trend": """
        WITH order_value AS (
            SELECT o.order_id,
                   TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS month,
                   SUM(oi.price + oi.freight_value) AS order_total
            FROM olist_orders o
            JOIN olist_order_items oi ON o.order_id = oi.order_id
            WHERE o.order_status = 'delivered'
            GROUP BY o.order_id, o.order_purchase_timestamp
        )
        SELECT month, COUNT(*) AS order_cnt,
               ROUND(SUM(order_total)::numeric, 2) AS gmv,
               ROUND(AVG(order_total)::numeric, 2) AS avg_order_value
        FROM order_value GROUP BY month ORDER BY month
    """,
    "order_status": """
        SELECT order_status, COUNT(*) AS cnt,
               ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
        FROM olist_orders GROUP BY order_status ORDER BY cnt DESC
    """,
    "rfm_tiers": """
        WITH max_date AS (SELECT MAX(order_purchase_timestamp) AS max_dt FROM olist_orders),
        rfm AS (
            SELECT c.customer_unique_id,
                   MAX(o.order_purchase_timestamp) AS last_order,
                   COUNT(DISTINCT o.order_id) AS freq,
                   SUM(oi.price + oi.freight_value) AS monetary
            FROM olist_customers c
            JOIN olist_orders o ON c.customer_id = o.customer_id
            JOIN olist_order_items oi ON o.order_id = oi.order_id
            WHERE o.order_status = 'delivered'
            GROUP BY c.customer_unique_id
        ),
        scored AS (
            SELECT r.customer_unique_id, r.freq, r.monetary,
                   NTILE(4) OVER (ORDER BY (md.max_dt::date - r.last_order::date) DESC) AS r_score,
                   NTILE(4) OVER (ORDER BY r.freq) AS f_score,
                   NTILE(4) OVER (ORDER BY r.monetary) AS m_score
            FROM rfm r CROSS JOIN max_date md
        ),
        tiered AS (
            SELECT customer_unique_id, monetary,
                   CASE
                       WHEN r_score >= 4 AND f_score >= 4 THEN '核心价值用户'
                       WHEN r_score >= 3 AND f_score >= 3 THEN '活跃用户'
                       WHEN r_score <= 2 AND f_score >= 4 THEN '高价值流失预警'
                       WHEN r_score <= 2 AND f_score <= 2 THEN '流失用户'
                       ELSE '一般用户'
                   END AS user_tier
            FROM scored
        )
        SELECT user_tier, COUNT(*) AS user_cnt,
               ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS user_pct,
               ROUND(SUM(monetary)::numeric, 2) AS total_contribution,
               ROUND((100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER ())::numeric, 2) AS contribution_pct
        FROM tiered GROUP BY user_tier ORDER BY user_cnt DESC
    """,
    "retention": """
        WITH first_purchase AS (
            SELECT c.customer_unique_id, MIN(o.order_purchase_timestamp) AS first_order_dt
            FROM olist_customers c JOIN olist_orders o ON c.customer_id = o.customer_id
            WHERE o.order_status = 'delivered'
            GROUP BY c.customer_unique_id
        ),
        total_users AS (SELECT COUNT(*) AS n FROM first_purchase),
        retained AS (
            SELECT fp.customer_unique_id,
                   (DATE_PART('year', o.order_purchase_timestamp)::int * 12 + DATE_PART('month', o.order_purchase_timestamp)::int)
                   - (DATE_PART('year', fp.first_order_dt)::int * 12 + DATE_PART('month', fp.first_order_dt)::int) AS month_diff
            FROM first_purchase fp
            JOIN olist_customers c ON c.customer_unique_id = fp.customer_unique_id
            JOIN olist_orders o ON o.customer_id = c.customer_id
            WHERE o.order_status = 'delivered'
        )
        SELECT month_diff, COUNT(DISTINCT customer_unique_id) AS retained_users,
               (SELECT n FROM total_users) AS total_users,
               ROUND((100.0 * COUNT(DISTINCT customer_unique_id) / (SELECT n FROM total_users))::numeric, 2) AS retention_rate_pct
        FROM retained GROUP BY month_diff ORDER BY month_diff
    """,
    "category_top10": """
        SELECT pt.product_category_name_english AS category,
               COUNT(DISTINCT oi.order_id) AS order_cnt,
               ROUND(SUM(oi.price)::numeric, 2) AS gmv
        FROM olist_order_items oi
        JOIN olist_products p ON oi.product_id = p.product_id
        JOIN product_category_name_translation pt ON p.product_category_name = pt.product_category_name
        JOIN olist_orders o ON oi.order_id = o.order_id
        WHERE o.order_status = 'delivered'
        GROUP BY pt.product_category_name_english
        ORDER BY gmv DESC LIMIT 10
    """,
    "state_top10": """
        SELECT c.customer_state, COUNT(DISTINCT o.order_id) AS order_cnt,
               ROUND(SUM(oi.price)::numeric, 2) AS gmv
        FROM olist_orders o
        JOIN olist_customers c ON o.customer_id = c.customer_id
        JOIN olist_order_items oi ON o.order_id = oi.order_id
        WHERE o.order_status = 'delivered'
        GROUP BY c.customer_state ORDER BY order_cnt DESC LIMIT 10
    """,
}

for name, q in QUERIES.items():
    sql = "COPY (" + q.strip().rstrip(";") + ") TO STDOUT WITH CSV HEADER"
    r = subprocess.run(
        ["docker", "exec", "olist-postgres", "psql", "-U", "postgres", "-d", "olist", "-q", "-c", sql],
        capture_output=True, text=True, encoding="utf-8", errors="replace",
    )
    if r.returncode != 0:
        print(f"[FAIL] {name}: {r.stderr}")
        continue
    path = os.path.join(OUT, f"{name}.csv")
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(r.stdout)
    nlines = r.stdout.count("\n")
    print(f"[OK] {name}.csv  ({nlines} 行)")
