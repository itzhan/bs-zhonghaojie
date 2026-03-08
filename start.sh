#!/usr/bin/env bash
# ============================================================
#  家庭智能财务管理系统 —— 一键启动脚本 (Mac / Linux)
# ============================================================
set -euo pipefail

# ---------- 路径 ----------
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKEND_DIR="$PROJECT_DIR/family-finance-backend"
ADMIN_DIR="$PROJECT_DIR/family-finance-admin"
PORTAL_DIR="$PROJECT_DIR/family-finance-portal"
SQL_DIR="$PROJECT_DIR/sql"
PID_DIR="$PROJECT_DIR/.pids"
LOG_DIR="$PROJECT_DIR/.logs"

mkdir -p "$PID_DIR" "$LOG_DIR"

# ---------- 数据库配置 ----------
DB_HOST="localhost"
DB_PORT="3306"
DB_USER="root"
DB_PASS="ab123168"
DB_NAME="family_finance"

# ---------- 服务端口 ----------
PORT_BACKEND=8080
PORT_ADMIN=8848
PORT_PORTAL=5173

# ---------- 颜色 ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# ---------- 工具函数 ----------
info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; }
backend() { echo -e "${CYAN}[后端]${NC} $*"; }
admin()   { echo -e "${MAGENTA}[管理端]${NC} $*"; }
portal()  { echo -e "${BLUE}[用户端]${NC} $*"; }

banner() {
    echo -e "${BOLD}${GREEN}"
    echo "╔══════════════════════════════════════════════════╗"
    echo "║                                                  ║"
    echo "║        家庭智能财务管理系统  启动脚本             ║"
    echo "║                                                  ║"
    echo "╚══════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_command() {
    if ! command -v "$1" &>/dev/null; then
        error "$1 未安装，请先安装 $1"
        return 1
    fi
}

check_port() {
    local port=$1
    local name=$2
    if lsof -iTCP:"$port" -sTCP:LISTEN -P -n &>/dev/null; then
        error "端口 $port ($name) 已被占用："
        lsof -iTCP:"$port" -sTCP:LISTEN -P -n 2>/dev/null | head -5
        return 1
    fi
}

wait_for_port() {
    local port=$1
    local name=$2
    local timeout=${3:-120}
    local elapsed=0
    while ! lsof -iTCP:"$port" -sTCP:LISTEN -P -n &>/dev/null; do
        if [ $elapsed -ge $timeout ]; then
            error "$name 在 ${timeout}s 内未能启动，请检查日志: $LOG_DIR"
            return 1
        fi
        sleep 2
        elapsed=$((elapsed + 2))
    done
}

mysql_cmd() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$@" 2>/dev/null
}

# ---------- 清理函数 (Ctrl+C) ----------
cleanup() {
    echo ""
    warn "收到中断信号，正在停止所有服务..."
    if [ -f "$PROJECT_DIR/stop.sh" ]; then
        bash "$PROJECT_DIR/stop.sh"
    fi
    exit 0
}
trap cleanup SIGINT SIGTERM

# ============================================================
#  主流程
# ============================================================
banner

# -------- 1. 环境检查 & 自动安装 --------
info "正在检查运行环境..."

# 先确保 brew 可用
if ! command -v brew &>/dev/null; then
    error "未检测到 Homebrew，请先手动安装: https://brew.sh"
    error '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
fi
info "  ✓ brew  ($(command -v brew))"

# ---------- 自动安装缺失工具 ----------

# Java 17
if ! command -v java &>/dev/null; then
    warn "java 未安装，正在通过 brew 安装 Temurin 17 ..."
    brew install --cask temurin@17
    # 刷新 shell 路径
    export PATH="/Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home/bin:$PATH"
    if ! command -v java &>/dev/null; then
        error "java 安装失败，请手动安装 JDK 17"
        exit 1
    fi
    info "  ✓ java 已自动安装"
else
    info "  ✓ java  ($(command -v java))"
fi

# Maven
if ! command -v mvn &>/dev/null; then
    warn "mvn 未安装，正在通过 brew 安装 Maven ..."
    brew install maven
    if ! command -v mvn &>/dev/null; then
        error "mvn 安装失败，请手动安装 Maven"
        exit 1
    fi
    info "  ✓ mvn 已自动安装"
else
    info "  ✓ mvn  ($(command -v mvn))"
fi

# Node.js
if ! command -v node &>/dev/null; then
    warn "node 未安装，正在通过 brew 安装 Node.js ..."
    brew install node
    if ! command -v node &>/dev/null; then
        error "node 安装失败，请手动安装 Node.js"
        exit 1
    fi
    info "  ✓ node 已自动安装"
else
    info "  ✓ node  ($(command -v node))"
fi

# pnpm
if ! command -v pnpm &>/dev/null; then
    warn "pnpm 未安装，正在通过 brew 安装 pnpm ..."
    brew install pnpm
    if ! command -v pnpm &>/dev/null; then
        error "pnpm 安装失败，请手动安装 pnpm"
        exit 1
    fi
    info "  ✓ pnpm 已自动安装"
else
    info "  ✓ pnpm  ($(command -v pnpm))"
fi

# MySQL
if ! command -v mysql &>/dev/null; then
    warn "mysql 未安装，正在通过 brew 安装 MySQL ..."
    brew install mysql
    if ! command -v mysql &>/dev/null; then
        error "mysql 安装失败，请手动安装 MySQL"
        exit 1
    fi
    info "  ✓ mysql 已自动安装"
else
    info "  ✓ mysql  ($(command -v mysql))"
fi

info "  Java 版本: $(java -version 2>&1 | head -1)"
info "  Node 版本: $(node --version)"
info "  pnpm 版本: $(pnpm --version)"

# -------- 2. MySQL 服务检查 --------
info "正在检查 MySQL 服务..."

MYSQL_RUNNING=0
if [[ "$(uname)" == "Darwin" ]]; then
    # macOS: try brew services first, then mysqladmin
    if brew services list 2>/dev/null | grep -q "mysql.*started"; then
        MYSQL_RUNNING=1
    fi
fi

# fallback: try mysqladmin ping
if [ $MYSQL_RUNNING -eq 0 ]; then
    if mysqladmin -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" ping &>/dev/null; then
        MYSQL_RUNNING=1
    fi
fi

if [ $MYSQL_RUNNING -eq 0 ]; then
    warn "MySQL 服务似乎未运行"
    if [[ "$(uname)" == "Darwin" ]]; then
        info "尝试通过 brew services 启动 MySQL..."
        brew services start mysql 2>/dev/null || brew services start mysql@8.0 2>/dev/null || true
        sleep 3
        if mysqladmin -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" ping &>/dev/null; then
            info "  ✓ MySQL 已成功启动"
        else
            error "无法启动 MySQL，请手动启动后重试"
            exit 1
        fi
    else
        error "请先启动 MySQL 服务 (sudo systemctl start mysql)"
        exit 1
    fi
else
    info "  ✓ MySQL 服务正在运行"
fi

# -------- 3. 数据库初始化 --------
info "正在检查数据库..."

DB_EXISTS=$(mysql_cmd -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME='$DB_NAME'" --skip-column-names 2>/dev/null || true)

if [ -z "$DB_EXISTS" ]; then
    warn "数据库 $DB_NAME 不存在，正在初始化..."

    if [ ! -f "$SQL_DIR/init.sql" ]; then
        error "找不到 $SQL_DIR/init.sql"
        exit 1
    fi

    info "  → 导入 init.sql ..."
    mysql_cmd --default-character-set=utf8mb4 < "$SQL_DIR/init.sql"

    if [ -f "$SQL_DIR/data.sql" ]; then
        info "  → 导入 data.sql ..."
        mysql_cmd --default-character-set=utf8mb4 "$DB_NAME" < "$SQL_DIR/data.sql"
    fi

    info "  ✓ 数据库初始化完成"
else
    info "  ✓ 数据库 $DB_NAME 已存在"
fi

# -------- 4. 端口检查 (占用则自动强制释放) --------
info "正在检查端口..."

kill_port() {
    local port=$1
    local name=$2
    if lsof -iTCP:"$port" -sTCP:LISTEN -P -n &>/dev/null; then
        local pids
        pids=$(lsof -iTCP:"$port" -sTCP:LISTEN -t 2>/dev/null || true)
        if [ -n "$pids" ]; then
            warn "端口 $port ($name) 被占用，正在自动释放..."
            for pid in $pids; do
                local proc_name
                proc_name=$(ps -p "$pid" -o comm= 2>/dev/null || echo "未知进程")
                warn "  → kill PID $pid ($proc_name)"
                kill -9 "$pid" 2>/dev/null || true
            done
            sleep 1
            if lsof -iTCP:"$port" -sTCP:LISTEN -P -n &>/dev/null; then
                error "端口 $port 释放失败，请手动处理"
                exit 1
            fi
            info "  ✓ 端口 $port 已释放"
        fi
    fi
}

kill_port $PORT_BACKEND "后端"
kill_port $PORT_ADMIN   "管理端"
kill_port $PORT_PORTAL  "用户端"
info "  ✓ 端口 $PORT_BACKEND, $PORT_ADMIN, $PORT_PORTAL 可用"

# -------- 5. 依赖安装 --------
info "正在检查项目依赖..."

# 后端: 检查 target 目录
if [ ! -d "$BACKEND_DIR/target/classes" ]; then
    backend "首次运行，正在编译后端项目 (mvn compile) ..."
    (cd "$BACKEND_DIR" && mvn compile -q -DskipTests) || {
        error "后端编译失败，请检查错误信息"
        exit 1
    }
    backend "  ✓ 后端编译完成"
else
    backend "  ✓ 后端已编译"
fi

# 管理端: 检查 node_modules
if [ ! -d "$ADMIN_DIR/node_modules" ]; then
    admin "首次运行，正在安装管理端依赖 (pnpm install) ..."
    (cd "$ADMIN_DIR" && pnpm install --frozen-lockfile 2>/dev/null || pnpm install) || {
        error "管理端依赖安装失败"
        exit 1
    }
    admin "  ✓ 管理端依赖安装完成"
else
    admin "  ✓ 管理端依赖已安装"
fi

# 用户端: 检查 node_modules
if [ ! -d "$PORTAL_DIR/node_modules" ]; then
    portal "首次运行，正在安装用户端依赖 (pnpm install) ..."
    (cd "$PORTAL_DIR" && pnpm install --frozen-lockfile 2>/dev/null || pnpm install) || {
        error "用户端依赖安装失败"
        exit 1
    }
    portal "  ✓ 用户端依赖安装完成"
else
    portal "  ✓ 用户端依赖已安装"
fi

# -------- 6. 启动服务 --------
echo ""
info "正在启动所有服务..."
echo ""

# 6.1 启动后端
backend "正在启动 Spring Boot 后端 (端口 $PORT_BACKEND) ..."
cd "$BACKEND_DIR"
nohup mvn spring-boot:run -DskipTests \
    > "$LOG_DIR/backend.log" 2>&1 &
BACKEND_PID=$!
echo "$BACKEND_PID" > "$PID_DIR/backend.pid"
backend "  PID: $BACKEND_PID  日志: $LOG_DIR/backend.log"

# 6.2 启动管理端
admin "正在启动管理端 (端口 $PORT_ADMIN) ..."
cd "$ADMIN_DIR"
nohup pnpm dev \
    > "$LOG_DIR/admin.log" 2>&1 &
ADMIN_PID=$!
echo "$ADMIN_PID" > "$PID_DIR/admin.pid"
admin "  PID: $ADMIN_PID  日志: $LOG_DIR/admin.log"

# 6.3 启动用户端
portal "正在启动用户端 (端口 $PORT_PORTAL) ..."
cd "$PORTAL_DIR"
nohup pnpm dev \
    > "$LOG_DIR/portal.log" 2>&1 &
PORTAL_PID=$!
echo "$PORTAL_PID" > "$PID_DIR/portal.pid"
portal "  PID: $PORTAL_PID  日志: $LOG_DIR/portal.log"

cd "$PROJECT_DIR"

# -------- 7. 等待服务就绪 --------
echo ""
info "等待服务启动..."

# 前端通常启动较快
portal "等待用户端就绪..."
if wait_for_port $PORT_PORTAL "用户端" 60; then
    portal "  ✓ 用户端已就绪"
fi

admin "等待管理端就绪..."
if wait_for_port $PORT_ADMIN "管理端" 60; then
    admin "  ✓ 管理端已就绪"
fi

backend "等待后端就绪 (可能需要 30-90 秒) ..."
if wait_for_port $PORT_BACKEND "后端" 120; then
    backend "  ✓ 后端已就绪"
fi

# -------- 8. 打印访问信息 --------
echo ""
echo -e "${BOLD}${GREEN}╔══════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${GREEN}║         所有服务已成功启动!                      ║${NC}"
echo -e "${BOLD}${GREEN}╠══════════════════════════════════════════════════╣${NC}"
echo -e "${BOLD}${GREEN}║${NC}                                                  ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}  ${CYAN}后端 API${NC}   http://localhost:${PORT_BACKEND}/api        ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}  ${MAGENTA}管理后台${NC}   http://localhost:${PORT_ADMIN}            ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}  ${BLUE}用户门户${NC}   http://localhost:${PORT_PORTAL}            ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}                                                  ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}╠══════════════════════════════════════════════════╣${NC}"
echo -e "${BOLD}${GREEN}║${NC}  ${BOLD}测试账号:${NC}                                      ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}    管理员    admin / 123456                       ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}    普通用户  zhj / 123456 (钟浩杰)                ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}    普通用户  wangfang / 123456 (王芳)             ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}                                                  ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}╠══════════════════════════════════════════════════╣${NC}"
echo -e "${BOLD}${GREEN}║${NC}  按 ${RED}Ctrl+C${NC} 可停止所有服务                        ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}║${NC}  或运行 ${YELLOW}./stop.sh${NC} 停止所有服务                   ${BOLD}${GREEN}║${NC}"
echo -e "${BOLD}${GREEN}╚══════════════════════════════════════════════════╝${NC}"
echo ""

# -------- 9. 实时日志跟踪 --------
info "正在实时跟踪所有服务日志，错误信息将直接显示..."
info "按 ${RED}Ctrl+C${NC} 可停止所有服务\n"

# 用 tail -f 合并跟踪三个日志文件，带前缀区分来源
tail -f "$LOG_DIR/backend.log" "$LOG_DIR/admin.log" "$LOG_DIR/portal.log" 2>/dev/null &
TAIL_PID=$!
echo "$TAIL_PID" > "$PID_DIR/tail.pid"

# 等待子进程（tail），Ctrl+C 时触发 cleanup
wait $TAIL_PID 2>/dev/null
