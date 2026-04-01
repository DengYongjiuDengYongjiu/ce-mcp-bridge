#!/system/bin/sh
# CE MCP HTTP Bridge 停止脚本
# 使用方法：./stop-bridge.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PID_FILE="$SCRIPT_DIR/../bridge.pid"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}正在停止 CE MCP HTTP 桥接服务...${NC}"

if [ ! -f "$PID_FILE" ]; then
    echo -e "${RED}错误：未找到 PID 文件${NC}"
    echo "服务可能未运行"
    exit 1
fi

PID=$(cat "$PID_FILE")

if ! ps -p "$PID" > /dev/null 2>&1; then
    echo -e "${YELLOW}服务未运行 (PID: $PID)${NC}"
    rm -f "$PID_FILE"
    exit 0
fi

echo "停止进程 (PID: $PID)..."
kill "$PID" 2>/dev/null || true

# 等待进程结束
for i in {1..10}; do
    if ! ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${GREEN}服务已停止${NC}"
        rm -f "$PID_FILE"
        exit 0
    fi
    sleep 1
done

# 强制停止
echo "强制停止..."
kill -9 "$PID" 2>/dev/null || true
rm -f "$PID_FILE"

echo -e "${GREEN}服务已强制停止${NC}"
