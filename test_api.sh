#!/bin/bash
TOKEN="eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIyIiwidXNlcm5hbWUiOiJ6aGoiLCJyb2xlIjowLCJpYXQiOjE3NzE4MTgyNDcsImV4cCI6MTc3MTkwNDY0N30.3_vOvbQ37XOfeZsekQnsK7aO0YZnKdkLodVPSsh2YSA"
BASE="http://localhost:8080/api"
H="Authorization: Bearer $TOKEN"

echo "=========================================="
echo "  用户端 API 测试 (user: zhj)"
echo "=========================================="

# 1. Overview
echo -e "\n--- 1. Dashboard Overview ---"
curl -s "$BASE/statistics/overview" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    o=d['data']
    print(f'  ✅ monthIncome={o.get(\"monthIncome\")}, monthExpense={o.get(\"monthExpense\")}, totalAssets={o.get(\"totalAssets\")}')
    print(f'     budgets count={len(o.get(\"budgets\",[]))}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 2. Transactions (no filter)
echo -e "\n--- 2. Transactions (all) ---"
curl -s "$BASE/transactions?page=1&size=5" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ total={d[\"data\"][\"total\"]}, records_on_page={len(d[\"data\"][\"records\"])}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 3. Transactions filter type=1
echo -e "\n--- 3. Transactions (type=1, 支出) ---"
curl -s "$BASE/transactions?page=1&size=5&type=1" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ total={d[\"data\"][\"total\"]}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 4. Transactions filter type=2
echo -e "\n--- 4. Transactions (type=2, 收入) ---"
curl -s "$BASE/transactions?page=1&size=5&type=2" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ total={d[\"data\"][\"total\"]}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 5. Category tree (all)
echo -e "\n--- 5. Category Tree (all) ---"
curl -s "$BASE/categories/tree" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    cats=d['data']
    icons=[c.get('icon','') for c in cats if c.get('icon')]
    print(f'  ✅ categories={len(cats)}, with_icon={len(icons)}')
    print(f'     icon samples: {icons[:5]}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 6. Category tree (type=1)
echo -e "\n--- 6. Category Tree (type=1, 支出) ---"
curl -s "$BASE/categories/tree?type=1" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ expense_categories={len(d[\"data\"])}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 7. Accounts
echo -e "\n--- 7. Accounts ---"
curl -s "$BASE/accounts" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    accs=d['data']
    print(f'  ✅ accounts={len(accs)}')
    for a in accs[:3]:
        print(f'     {a[\"name\"]}: balance={a[\"balance\"]}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 8. Budgets
echo -e "\n--- 8. Budgets (2026-02) ---"
curl -s "$BASE/budgets?year=2026&month=2" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    budgets=d['data'] if isinstance(d['data'],list) else d['data'].get('records',d['data'])
    print(f'  ✅ budgets={len(budgets) if isinstance(budgets,list) else budgets}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 9. Trend
echo -e "\n--- 9. Statistics Trend (2026-02) ---"
curl -s "$BASE/statistics/trend?startDate=2026-02-01&endDate=2026-02-28" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    data=d['data']
    print(f'  ✅ data_points={len(data)}')
    if data:
        print(f'     first: {data[0]}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 10. Expense by category
echo -e "\n--- 10. Expense By Category (2026-02) ---"
curl -s "$BASE/statistics/expense-by-category?startDate=2026-02-01&endDate=2026-02-28" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    data=d['data']
    print(f'  ✅ categories={len(data)}')
    for c in data[:3]:
        print(f'     {c}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 11. Notifications (no type filter)
echo -e "\n--- 11. Notifications (all) ---"
curl -s "$BASE/notifications?page=1&size=5" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    data=d['data']
    print(f'  ✅ total={data.get(\"total\",\"?\")}, records={len(data.get(\"records\",[]))}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 12. Notifications (type=1)
echo -e "\n--- 12. Notifications (type=1) ---"
curl -s "$BASE/notifications?page=1&size=5&type=1" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    data=d['data']
    print(f'  ✅ total={data.get(\"total\",\"?\")}, records={len(data.get(\"records\",[]))}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 13. Unread count
echo -e "\n--- 13. Unread Count ---"
curl -s "$BASE/notifications/unread-count" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ unread={d[\"data\"]}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 14. Tags
echo -e "\n--- 14. Tags ---"
curl -s "$BASE/tags" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ tags={len(d[\"data\"])}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 15. Savings Goals
echo -e "\n--- 15. Savings Goals ---"
curl -s "$BASE/savings-goals" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    goals=d['data']
    print(f'  ✅ goals={len(goals)}')
    for g in goals[:2]:
        print(f'     {g.get(\"name\")}: target={g.get(\"targetAmount\")}, current={g.get(\"currentAmount\")}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 16. Schedules
echo -e "\n--- 16. Schedules ---"
curl -s "$BASE/schedules" -H "$H" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    scheds=d['data']
    print(f'  ✅ schedules={len(scheds)}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# =========== Admin APIs ===========
echo -e "\n=========================================="
echo "  管理端 API 测试 (user: admin)"
echo "=========================================="

# Login as admin
ADMIN_TOKEN=$(curl -s -X POST "$BASE/auth/login" -H "Content-Type: application/json" -d '{"username":"admin","password":"123456"}' | python3 -c "import sys,json;print(json.load(sys.stdin)['data']['token'])")
AH="Authorization: Bearer $ADMIN_TOKEN"

# 17. Admin Overview
echo -e "\n--- 17. Admin Overview ---"
curl -s "$BASE/statistics/admin-overview" -H "$AH" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    o=d['data']
    print(f'  ✅ totalUsers={o.get(\"totalUsers\")}, totalFamilies={o.get(\"totalFamilies\")}')
    print(f'     totalTransactions={o.get(\"totalTransactions\")}, pendingAudit={o.get(\"pendingAudit\")}')
    print(f'     totalIncome={o.get(\"totalIncome\")}, totalExpense={o.get(\"totalExpense\")}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 18. Admin - All Transactions
echo -e "\n--- 18. Admin - All Transactions ---"
curl -s "$BASE/transactions/all?page=1&size=5" -H "$AH" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ total={d[\"data\"][\"total\"]}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 19. Admin - Trend
echo -e "\n--- 19. Admin - Trend (2026-02) ---"
curl -s "$BASE/statistics/trend?startDate=2026-02-01&endDate=2026-02-28" -H "$AH" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ data_points={len(d[\"data\"])}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

# 20. Admin - Expense by Category
echo -e "\n--- 20. Admin - Expense By Category (2026-02) ---"
curl -s "$BASE/statistics/expense-by-category?startDate=2026-02-01&endDate=2026-02-28" -H "$AH" | python3 -c "
import sys,json
d=json.load(sys.stdin)
if d['code']==200:
    print(f'  ✅ categories={len(d[\"data\"])}')
else:
    print(f'  ❌ code={d[\"code\"]}, msg={d.get(\"message\")}')
"

echo -e "\n=========================================="
echo "  测试完成"
echo "=========================================="
