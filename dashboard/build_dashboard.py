# build_dashboard.py —— 把 6 个 CSV 注入 dashboard_template.html，生成 dashboard.html
# 用法：在 dashboard/ 目录下运行  python build_dashboard.py
import csv, json, os

BASE = "../dashboard_data"
FILES = ["monthly_trend", "order_status", "rfm_tiers", "retention", "category_top10", "state_top10"]

# RFM 分层名翻译成英文
TIER_MAP = {
    "一般用户": "Regular",
    "流失用户": "Churned",
    "活跃用户": "Active",
    "高价值流失预警": "High-value at risk",
    "核心价值用户": "Core value",
}

def conv(v):
    v = v.strip()
    for cast in (int, float):
        try:
            return cast(v)
        except ValueError:
            continue
    return v

data = {}
for name in FILES:
    rows = []
    with open(os.path.join(BASE, name + ".csv"), encoding="utf-8") as f:
        for row in csv.DictReader(f):
            rows.append({k: conv(v) for k, v in row.items()})
    if name == "rfm_tiers":
        for row in rows:
            row["user_tier"] = TIER_MAP.get(row["user_tier"], row["user_tier"])
    data[name] = rows

json_str = json.dumps(data, ensure_ascii=False)

with open("dashboard_template.html", encoding="utf-8") as f:
    template = f.read()

html = template.replace("__DATA_JSON__", json_str)

with open("dashboard.html", "w", encoding="utf-8") as f:
    f.write(html)

print("done, dashboard.html written,", len(html), "bytes")
