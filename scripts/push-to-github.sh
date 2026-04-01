#!/system/bin/sh
# GitHub 推送脚本 - 使用 Token 认证
# 使用方法：./push-to-github.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   CE MCP Bridge - GitHub 推送脚本          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# 输入 GitHub 用户名
echo -n -e "${YELLOW}请输入您的 GitHub 用户名：${NC}"
read GITHUB_USERNAME

if [ -z "$GITHUB_USERNAME" ]; then
    echo -e "${RED}错误：用户名不能为空${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}请输入您的 GitHub Token:${NC}"
echo -e "${BLUE}提示：Token 以 ghp_ 开头，输入时不会显示${NC}"
echo -n "> "
read -s GITHUB_TOKEN
echo ""

if [ -z "$GITHUB_TOKEN" ]; then
    echo -e "${RED}错误：Token 不能为空${NC}"
    exit 1
fi

REPO_NAME="ce-mcp-bridge"
REMOTE_URL="https://${GITHUB_TOKEN}@github.com/${GITHUB_USERNAME}/${REPO_NAME}.git"

echo ""
echo -e "${YELLOW}正在配置远程仓库...${NC}"

# 检查是否已有 remote
if git remote | grep -q "^origin$"; then
    echo "更新现有 remote..."
    git remote set-url origin "$REMOTE_URL"
else
    echo "添加新的 remote..."
    git remote add origin "$REMOTE_URL"
fi

echo ""
echo -e "${YELLOW}正在推送到 GitHub...${NC}"
echo -e "仓库：${GREEN}https://github.com/${GITHUB_USERNAME}/${REPO_NAME}${NC}"
echo ""

# 推送
if git push -u origin master 2>&1; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║   ✅ 推送成功！                            ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "访问您的仓库：${BLUE}https://github.com/${GITHUB_USERNAME}/${REPO_NAME}${NC}"
    echo ""
    echo -e "${YELLOW}提示:${NC}"
    echo "1. 访问上面的链接查看您的仓库"
    echo "2. 添加仓库描述和主题标签"
    echo "3. 分享给其他人使用！"
else
    echo ""
    echo -e "${RED}╔════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║   ❌ 推送失败                              ║${NC}"
    echo -e "${RED}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo "可能的原因:"
    echo "1. Token 无效或已过期"
    echo "2. 用户名错误"
    echo "3. 仓库不存在 (请先在 GitHub 创建空仓库)"
    echo "4. 网络连接问题"
    exit 1
fi
