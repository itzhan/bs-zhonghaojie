#!/usr/bin/env bash
# ============================================================
#  家庭智能财务管理系统 —— 停止脚本 (Mac / Linux)
# ============================================================

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PID_DIR="$PROJECT_DIR/.pids"

# ---------- 颜色 ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; }

echo -e "${BOLD}${RED}"
echo "╔══════════════════════════════════════════════════╗"
echo "║                                                  ║"
echo "║        家庭智能财务管理系统  停止脚本             ║"
echo "║                                                  ║"
echo "╚══════════════════════════════════════════════════╝"
echo -e "${NC}"

STOPPED=0

# ---------- 1. 通过 PID 文件停止 ----------
stop_by_pid() {
    local name=$1
    local pidfile=$2
    local color=$3

    if [ -f "$pidfile" ]; then
        local pid
        pid=$(cat "$pidfile")
        if kill -0 "$pid" 2>/dev/null; then
            echo -e "  ${color}[$name]${NC} 正在停止 PID $pid ..."
            # 先尝试优雅停止，再强制
            kill "$pid" 2>/dev/null
            # 等待最多 10 秒
            local waited=0
            while kill -0 "$pid" 2>/dev/null && [ $waited -lt 10 ]; do
                sleep 1
                waited=$((waited + 1))
            done
            # 如果还活着就强制杀
            if kill -0 "$pid" 2>/dev/null; then
                kill -9 "$pid" 2>/dev/null || true
                echo -e "  ${color}[$name]${NC} 已强制停止 (PID $pid)"
            else
                echo -e "  ${color}[$name]${NC} ${GREEN}已停止${NC} (PID $pid)"
            fi
            # 同时清理子进程
            pkill -P "$pid" 2>/dev/null || true
            STOPPED=$((STOPPED + 1))
        else
            echo -e "  ${color}[$name]${NC} 进程 $pid 已不存在"
        fi
        rm -f "$pidfile"
    fi
}

info "正在通过 PID 文件停止服务..."
stop_by_pid "后端"   "$PID_DIR/backend.pid" "$CYAN"
stop_by_pid "管理端" "$PID_DIR/admin.pid"   "$MAGENTA"
stop_by_pid "用户端" "$PID_DIR/portal.pid"  "$BLUE"

# ---------- 2. 通过端口兜底清理 ----------
stop_by_port() {
    local port=$1
    local name=$2
    local color=$3

    local pids
    pids=$(lsof -iTCP:"$port" -sTCP:LISTEN -t 2>/dev/null || true)
    if [ -n "$pids" ]; then
        echo -e "  ${color}[$name]${NC} 发现端口 $port 仍被占用，正在清理..."
        for pid in $pids; do
            kill "$pid" 2>/dev/null || true
        done
        sleep 2
        # 强制清理
        pids=$(lsof -iTCP:"$port" -sTCP:LISTEN -t 2>/dev/null || true)
        for pid in $pids; do
            kill -9 "$pid" 2>/dev/null || true
        done
        STOPPED=$((STOPPED + 1))
        echo -e "  ${color}[$name]${NC} ${GREEN}端口 $port 已释放${NC}"
    fi
}

echo ""
info "正在通过端口进行兜底清理..."
stop_by_port 8080 "后端"   "$CYAN"
stop_by_port 8848 "管理端" "$MAGENTA"
stop_by_port 5173 "用户端" "$BLUE"

# ---------- 3. 清理 Maven spring-boot:run 残留的 Java 进程 ----------
JAVA_PIDS=$(pgrep -f "family-finance-backend" 2>/dev/null || true)
if [ -n "$JAVA_PIDS" ]; then
    info "发现后端残留 Java 进程，正在清理..."
    for pid in $JAVA_PIDS; do
        kill "$pid" 2>/dev/null || true
    done
    sleep 2
    JAVA_PIDS=$(pgrep -f "family-finance-backend" 2>/dev/null || true)
    for pid in $JAVA_PIDS; do
        kill -9 "$pid" 2>/dev/null || true
    done
fi

# ---------- 完成 ----------
echo ""
if [ $STOPPED -gt 0 ]; then
    info "${GREEN}所有服务已停止${NC}"
else
    info "没有发现正在运行的服务"
fi

# 清理 PID 目录
rm -f "$PID_DIR"/*.pid 2>/dev/null || true
echo ""
