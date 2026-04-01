#!/system/bin/sh
# CE MCP HTTP Bridge 启动脚本
# 使用方法：./start-bridge.sh [PORT]

set -e

# 配置
PORT="${1:-65535}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BRIDGE_SCRIPT="$SCRIPT_DIR/../src/ce-mcp-http-bridge.py"
LOG_FILE="$SCRIPT_DIR/../bridge.log"
PID_FILE="$SCRIPT_DIR/../bridge.pid"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=====================================${NC}"
echo -e "${GREEN}  CE MCP HTTP Bridge 启动脚本${NC}"
echo -e "${GREEN}=====================================${NC}"

# 检查 Python
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}错误：未找到 Python 3${NC}"
    exit 1
fi

# 检查 proot
if ! command -v proot &> /dev/null; then
    echo -e "${RED}错误：未找到 proot${NC}"
    echo "请安装：pkg install proot"
    exit 1
fi

# 检查 CE 目录
CE_ROOTFS="/data/data/com.cefilemanager.app/files/linux/rootfs"
if [ ! -d "$CE_ROOTFS" ]; then
    echo -e "${RED}错误：未找到 CE FileManager Linux 容器${NC}"
    echo "请确保已安装 CE FileManager App"
    exit 1
fi

# 检查桥接脚本
if [ ! -f "$BRIDGE_SCRIPT" ]; then
    echo -e "${RED}错误：未找到桥接脚本${NC}"
    echo "路径：$BRIDGE_SCRIPT"
    exit 1
fi

# 停止旧服务
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE")
    if ps -p "$OLD_PID" > /dev/null 2>&1; then
        echo -e "${YELLOW}检测到运行中的服务 (PID: $OLD_PID)，正在停止...${NC}"
        kill "$OLD_PID" 2>/dev/null || true
        sleep 2
    fi
    rm -f "$PID_FILE"
fi

# 启动服务
echo -e "${YELLOW}启动 CE MCP HTTP 桥接服务...${NC}"
echo -e "端口：${GREEN}$PORT${NC}"
echo -e "日志：${GREEN}$LOG_FILE${NC}"

nohup python3 "$BRIDGE_SCRIPT" "$PORT" > "$LOG_FILE" 2>&1 &
NEW_PID=$!
echo "$NEW_PID" > "$PID_FILE"

# 等待服务启动
echo "等待服务启动..."
sleep 5

# 检查服务状态
if ps -p "$NEW_PID" > /dev/null 2>&1; then
    echo -e "${GREEN}=====================================${NC}"
    echo -e "${GREEN}  服务启动成功！${NC}"
    echo -e "${GREEN}=====================================${NC}"
    echo ""
    echo -e "PID:      ${GREEN}$NEW_PID${NC}"
    echo -e "端口：    ${GREEN}http://127.0.0.1:$PORT${NC}"
    echo -e "健康检查：${GREEN}curl http://127.0.0.1:$PORT/health${NC}"
    echo -e "工具列表：${GREEN}curl http://127.0.0.1:$PORT/tools${NC}"
    echo -e "日志文件：${GREEN}$LOG_FILE${NC}"
    echo ""
    echo -e "${YELLOW}提示：使用 './stop-bridge.sh' 停止服务${NC}"
else
    echo -e "${RED}=====================================${NC}"
    echo -e "${RED}  服务启动失败！${NC}"
    echo -e "${RED}=====================================${NC}"
    echo ""
    echo "请查看日志："
    tail -20 "$LOG_FILE"
    exit 1
fi
