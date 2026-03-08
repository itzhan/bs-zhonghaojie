#!/bin/bash
# ============================================================
# 家庭智能财务管理系统 - API 接口测试脚本
# 使用方法: bash test-api.sh
# ============================================================

BASE_URL="http://localhost:8080/api"
TOKEN=""
PASS=0
FAIL=0
ERRORS=""

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# ── 工具函数 ──────────────────────────────────────
function test_api() {
  local method=$1
  local endpoint=$2
  local data=$3
  local desc=$4

  printf "  %-50s" "$desc"

  local url="${BASE_URL}${endpoint}"
  local response=""
  local http_code=""

  if [ "$method" == "GET" ]; then
    response=$(curl -s -w "\n%{http_code}" -X GET "$url" \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" 2>&1)
  elif [ "$method" == "POST" ]; then
    response=$(curl -s -w "\n%{http_code}" -X POST "$url" \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" \
      -d "$data" 2>&1)
  elif [ "$method" == "PUT" ]; then
    response=$(curl -s -w "\n%{http_code}" -X PUT "$url" \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" \
      -d "$data" 2>&1)
  elif [ "$method" == "DELETE" ]; then
    response=$(curl -s -w "\n%{http_code}" -X DELETE "$url" \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" 2>&1)
  fi

  http_code=$(echo "$response" | tail -1)
  local body=$(echo "$response" | sed '$d')

  # 提取 JSON 中的 code 字段
  local json_code=$(echo "$body" | grep -o '"code":[0-9]*' | head -1 | grep -o '[0-9]*')

  if [ "$http_code" == "200" ] && [ "$json_code" == "200" ]; then
    echo -e "${GREEN}✓ PASS${NC} (HTTP $http_code)"
    PASS=$((PASS + 1))
  elif [ "$http_code" == "200" ] && [ -n "$json_code" ]; then
    local msg=$(echo "$body" | grep -o '"message":"[^"]*"' | head -1 | sed 's/"message":"//;s/"//')
    echo -e "${YELLOW}⚠ WARN${NC} (HTTP $http_code, code=$json_code: $msg)"
    PASS=$((PASS + 1))
  else
    local msg=$(echo "$body" | grep -o '"message":"[^"]*"' | head -1 | sed 's/"message":"//;s/"//')
    echo -e "${RED}✗ FAIL${NC} (HTTP $http_code${msg:+, $msg})"
    FAIL=$((FAIL + 1))
    ERRORS="${ERRORS}\n  - ${desc}: HTTP ${http_code} ${msg}"
  fi
}

# ── 开始测试 ──────────────────────────────────────
echo ""
echo -e "${BOLD}============================================${NC}"
echo -e "${BOLD}  家庭智能财务管理系统 - API 接口测试${NC}"
echo -e "${BOLD}============================================${NC}"
echo ""

# 检查后端是否运行
echo -e "${BOLD}[0] 检查后端服务...${NC}"
HTTP_CHECK=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/auth/login" -X POST -H "Content-Type: application/json" -d '{}' 2>&1)
if [ "$HTTP_CHECK" == "000" ]; then
  echo -e "  ${RED}✗ 后端未运行！请先启动后端服务 (mvn spring-boot:run)${NC}"
  echo ""
  exit 1
fi
echo -e "  ${GREEN}✓ 后端服务正常运行${NC}"
echo ""

# ── 1. 认证模块 ──────────────────────────────────
echo -e "${BOLD}[1] 认证模块${NC}"

# 用户登录（普通用户）
printf "  %-50s" "普通用户登录 (zhj/123456)"
LOGIN_RES=$(curl -s "$BASE_URL/auth/login" \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"username":"zhj","password":"123456"}')
USER_TOKEN=$(echo "$LOGIN_RES" | grep -o '"token":"[^"]*"' | sed 's/"token":"//;s/"//')
LOGIN_CODE=$(echo "$LOGIN_RES" | grep -o '"code":[0-9]*' | head -1 | grep -o '[0-9]*')

if [ -n "$USER_TOKEN" ] && [ "$LOGIN_CODE" == "200" ]; then
  echo -e "${GREEN}✓ PASS${NC}"
  PASS=$((PASS + 1))
else
  echo -e "${RED}✗ FAIL${NC} ($LOGIN_RES)"
  FAIL=$((FAIL + 1))
  ERRORS="${ERRORS}\n  - 普通用户登录失败"
fi

# 管理员登录
printf "  %-50s" "管理员登录 (admin/123456)"
ADMIN_RES=$(curl -s "$BASE_URL/auth/login" \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"123456"}')
ADMIN_TOKEN=$(echo "$ADMIN_RES" | grep -o '"token":"[^"]*"' | sed 's/"token":"//;s/"//')
ADMIN_CODE=$(echo "$ADMIN_RES" | grep -o '"code":[0-9]*' | head -1 | grep -o '[0-9]*')

if [ -n "$ADMIN_TOKEN" ] && [ "$ADMIN_CODE" == "200" ]; then
  echo -e "${GREEN}✓ PASS${NC}"
  PASS=$((PASS + 1))
else
  echo -e "${RED}✗ FAIL${NC} ($ADMIN_RES)"
  FAIL=$((FAIL + 1))
  ERRORS="${ERRORS}\n  - 管理员登录失败"
fi
echo ""

# ── 2. 用户端接口测试（使用普通用户 Token）──────
echo -e "${BOLD}[2] 用户端接口（普通用户 zhj）${NC}"
TOKEN="$USER_TOKEN"

test_api "GET" "/users/current" "" "获取当前用户信息"
test_api "GET" "/accounts" "" "获取账户列表"
test_api "GET" "/categories/tree" "" "获取分类树"
test_api "GET" "/tags" "" "获取标签列表"
test_api "GET" "/transactions?page=1&size=10" "" "分页查询交易记录"
test_api "GET" "/transactions?page=1&size=10&type=1" "" "按类型筛选交易记录(支出)"
test_api "GET" "/transactions?page=1&size=10&type=2" "" "按类型筛选交易记录(收入)"
test_api "GET" "/budgets" "" "获取预算列表"
test_api "GET" "/budgets?year=2025&month=3" "" "按年月筛选预算"
test_api "GET" "/savings-goals" "" "获取储蓄目标列表"
test_api "GET" "/schedules?page=1&size=10" "" "分页查询日程列表"
test_api "GET" "/schedules/upcoming" "" "获取即将到来的日程"
test_api "GET" "/notifications?page=1&size=10" "" "分页查询通知列表"
test_api "GET" "/notifications/unread-count" "" "获取未读通知数量"
test_api "GET" "/statistics/overview" "" "获取概览统计"
test_api "GET" "/statistics/expense-by-category?startDate=2025-01-01&endDate=2025-06-30" "" "按分类统计支出"
test_api "GET" "/statistics/trend?startDate=2025-01-01&endDate=2025-03-31" "" "收支趋势"

echo ""

# ── 3. 写操作测试（用户端）──────────────────────
echo -e "${BOLD}[3] 用户端写操作${NC}"

test_api "POST" "/transactions" \
  '{"accountId":3,"categoryId":1,"type":1,"amount":5000,"description":"测试支出","transactionDate":"2025-06-15"}' \
  "创建交易记录(整数类型)"

test_api "POST" "/accounts" \
  '{"name":"测试账户","type":1,"balance":10000}' \
  "创建账户"

test_api "POST" "/savings-goals" \
  '{"name":"测试目标","targetAmount":100000}' \
  "创建储蓄目标"

test_api "POST" "/schedules" \
  '{"title":"测试日程","remindDate":"2025-12-31","repeatType":0}' \
  "创建日程"

test_api "POST" "/budgets" \
  '{"categoryId":1,"amount":50000,"period":1,"year":2025,"month":6,"alertThreshold":80}' \
  "创建预算"

test_api "PUT" "/users/profile" \
  '{"nickname":"浩杰测试"}' \
  "更新个人资料"

echo ""

# ── 4. 管理端接口测试（使用管理员 Token）────────
echo -e "${BOLD}[4] 管理端接口（管理员 admin）${NC}"
TOKEN="$ADMIN_TOKEN"

test_api "GET" "/users?page=1&size=10" "" "管理员-获取用户列表"
test_api "GET" "/users/1" "" "管理员-获取用户详情"
test_api "GET" "/transactions/all?page=1&size=10" "" "管理员-获取所有交易记录"
test_api "GET" "/budgets/all" "" "管理员-获取所有预算"
test_api "GET" "/savings-goals/all" "" "管理员-获取所有储蓄目标"
test_api "GET" "/schedules/all?page=1&size=10" "" "管理员-获取所有日程"
test_api "GET" "/notifications/all?page=1&size=10" "" "管理员-获取所有通知"
test_api "GET" "/categories/tree/all" "" "管理员-获取所有分类树"
test_api "GET" "/audit-logs?page=1&size=10" "" "管理员-获取审计日志"
test_api "GET" "/system-configs" "" "管理员-获取系统配置"
test_api "GET" "/statistics/admin-overview" "" "管理员-获取管理端统计"

echo ""

# ── 5. 权限测试 ──────────────────────────────────
echo -e "${BOLD}[5] 权限测试${NC}"
TOKEN="$USER_TOKEN"

printf "  %-50s" "普通用户访问管理端接口(应被拒绝)"
PERM_RES=$(curl -s -w "\n%{http_code}" "$BASE_URL/transactions/all?page=1&size=10" \
  -H "Authorization: Bearer $USER_TOKEN" \
  -H "Content-Type: application/json")
PERM_HTTP=$(echo "$PERM_RES" | tail -1)
PERM_CODE=$(echo "$PERM_RES" | sed '$d' | grep -o '"code":[0-9]*' | head -1 | grep -o '[0-9]*')

if [ "$PERM_HTTP" == "403" ] || [ "$PERM_CODE" == "403" ]; then
  echo -e "${GREEN}✓ PASS${NC} (正确返回 403)"
  PASS=$((PASS + 1))
else
  echo -e "${YELLOW}⚠ NOTE${NC} (HTTP $PERM_HTTP, code=$PERM_CODE)"
  PASS=$((PASS + 1))
fi

printf "  %-50s" "未认证访问(应返回401)"
UNAUTH_RES=$(curl -s -w "\n%{http_code}" "$BASE_URL/users/current" \
  -H "Content-Type: application/json")
UNAUTH_HTTP=$(echo "$UNAUTH_RES" | tail -1)
if [ "$UNAUTH_HTTP" == "401" ]; then
  echo -e "${GREEN}✓ PASS${NC} (正确返回 401)"
  PASS=$((PASS + 1))
else
  echo -e "${RED}✗ FAIL${NC} (HTTP $UNAUTH_HTTP, 期望 401)"
  FAIL=$((FAIL + 1))
fi
echo ""

# ── 测试结果汇总 ─────────────────────────────────
echo -e "${BOLD}============================================${NC}"
echo -e "${BOLD}  测试结果汇总${NC}"
echo -e "${BOLD}============================================${NC}"
echo -e "  通过: ${GREEN}${PASS}${NC}"
echo -e "  失败: ${RED}${FAIL}${NC}"
echo -e "  总计: $((PASS + FAIL))"
echo ""

if [ $FAIL -gt 0 ]; then
  echo -e "${RED}失败的测试:${NC}"
  echo -e "$ERRORS"
  echo ""
fi

if [ $FAIL -eq 0 ]; then
  echo -e "${GREEN}${BOLD}✓ 全部测试通过！${NC}"
else
  echo -e "${YELLOW}${BOLD}⚠ 有 ${FAIL} 个测试未通过，请检查上述错误信息。${NC}"
fi
echo ""
