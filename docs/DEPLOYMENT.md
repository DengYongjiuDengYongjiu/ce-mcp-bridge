# 部署到 GitHub 指南

## 📋 准备工作

### 1. 创建 GitHub 仓库

1. 访问 [GitHub](https://github.com)
2. 点击右上角 "+" → "New repository"
3. 填写仓库信息:
   - Repository name: `ce-mcp-bridge`
   - Description: `CE MCP HTTP Bridge - 将 CE 的 118 个工具通过 HTTP API 暴露`
   - Visibility: Public (或 Private)
   - **不要** 勾选 "Initialize this repository with a README"
4. 点击 "Create repository"

### 2. 配置 Git

```bash
# 设置 Git 用户信息 (如果未设置)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## 🚀 推送代码

### 方式 1: HTTPS (推荐新手)

```bash
cd /data/data/com.termux/files/home/ce-mcp-bridge-github

# 添加远程仓库 (替换 YOUR_USERNAME 为你的 GitHub 用户名)
git remote add origin https://github.com/YOUR_USERNAME/ce-mcp-bridge.git

# 推送到 GitHub
git push -u origin master
```

### 方式 2: SSH (推荐)

```bash
cd /data/data/com.termux/files/home/ce-mcp-bridge-github

# 生成 SSH 密钥 (如果没有)
ssh-keygen -t ed25519 -C "your.email@example.com"

# 查看公钥
cat ~/.ssh/id_ed25519.pub

# 将公钥添加到 GitHub:
# Settings → SSH and GPG keys → New SSH key

# 添加远程仓库
git remote add origin git@github.com:YOUR_USERNAME/ce-mcp-bridge.git

# 推送到 GitHub
git push -u origin master
```

## 📝 后续更新

```bash
# 修改代码后

# 1. 查看变更
git status

# 2. 添加变更
git add .

# 3. 提交变更
git commit -m "描述你的更改"

# 4. 推送到 GitHub
git push
```

## 🔧 常见问题

### Q: 推送失败 - 权限错误

**HTTPS 方式:**
```bash
# 使用 token 代替密码
git remote set-url origin https://YOUR_TOKEN@github.com/YOUR_USERNAME/ce-mcp-bridge.git
git push
```

生成 Token: GitHub → Settings → Developer settings → Personal access tokens

**SSH 方式:**
```bash
# 测试 SSH 连接
ssh -T git@github.com

# 如果失败，检查 SSH 密钥是否正确添加
```

### Q: 推送失败 - 远程仓库已有内容

```bash
# 拉取远程内容并合并
git pull origin master --allow-unrelated-histories
git push -u origin master
```

### Q: 想修改最近一次提交

```bash
# 修改文件后
git add .
git commit --amend --no-edit
git push -f origin master
```

## 📊 查看仓库状态

```bash
# 查看远程仓库
git remote -v

# 查看提交历史
git log --oneline

# 查看分支
git branch -a
```

## 🎉 完成

推送成功后，你的仓库将包含:

- ✅ 完整的源代码
- ✅ 详细的使用文档
- ✅ 示例代码
- ✅ 启动/停止脚本
- ✅ MIT 许可证

访问 `https://github.com/YOUR_USERNAME/ce-mcp-bridge` 查看你的仓库!

---

## 📌 额外建议

### 添加 GitHub Actions (可选)

创建 `.github/workflows/ci.yml`:

```yaml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.8'
      - name: Check syntax
        run: python3 -m py_compile src/ce-mcp-http-bridge.py
```

### 添加 Release (可选)

```bash
# 打标签
git tag -a v1.0.0 -m "First release"
git push origin v1.0.0
```

### 添加徽章到 README

```markdown
[![Stars](https://img.shields.io/github/stars/YOUR_USERNAME/ce-mcp-bridge)]()
[![Forks](https://img.shields.io/github/forks/YOUR_USERNAME/ce-mcp-bridge)]()
[![Issues](https://img.shields.io/github/issues/YOUR_USERNAME/ce-mcp-bridge)]()
[![License](https://img.shields.io/github/license/YOUR_USERNAME/ce-mcp-bridge)]()
```

---

*最后更新：2026-04-01*
