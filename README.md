# CE MCP HTTP Bridge

[![Platform](https://img.shields.io/badge/platform-Android-blue)]()
[![Python](https://img.shields.io/badge/python-3.8+-green.svg)]()
[![License](https://img.shields.io/badge/license-MIT-blue.svg)]()
[![Tools](https://img.shields.io/badge/tools-118-orange.svg)]()

将 CE FileManager 的 MCP 工具通过 HTTP API 暴露，让 AI 助手（如 Claude）可以直接调用 CE 的 118 个强大工具。

## 🎯 项目简介

CE FileManager 内置了强大的 ToolHost 服务，提供 118 个系统级工具（文件操作、APK 分析、进程管理等），但使用的是自定义协议。本项目通过 HTTP 桥接，将这些工具转换为标准 REST API，方便 AI 助手和第三方应用调用。

## ✨ 特性

- 🔌 **118 个 CE 工具** - 文件、APK、DEX、系统、网络等全方位能力
- 🌐 **HTTP REST API** - 简单易用的 JSON 接口
- 🚀 **智能路由** - 通过 `cemcp` 入口自动路由到最佳工具
- 📦 **proot 隔离** - 在 Linux 容器中安全运行
- 🔧 **易于集成** - 支持 curl、Python、Node.js 等任何 HTTP 客户端

## 🚀 快速开始

### 环境要求

- Android 设备（已 Root）
- CE FileManager App
- Python 3.8+
- Termux (proot)

### 安装

```bash
# 1. 克隆仓库
git clone https://github.com/YOUR_USERNAME/ce-mcp-bridge.git
cd ce-mcp-bridge

# 2. 设置执行权限
chmod +x src/ce-mcp-http-bridge.py
chmod +x scripts/start-bridge.sh
```

### 启动服务

```bash
# 方式 1: 直接启动
python3 src/ce-mcp-http-bridge.py 65535

# 方式 2: 后台运行
nohup python3 src/ce-mcp-http-bridge.py 65535 > bridge.log 2>&1 &

# 方式 3: 使用启动脚本
./scripts/start-bridge.sh
```

### 验证安装

```bash
# 健康检查
curl http://127.0.0.1:65535/health

# 获取工具列表
curl http://127.0.0.1:65535/tools

# 调用工具
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{"name": "cemcp", "arguments": {"action": "fs.list", "args": {"path": "/sdcard"}}}'
```

## 📚 API 文档

### 端点

| 端点 | 方法 | 说明 |
|------|------|------|
| `/health` | GET | 健康检查 |
| `/tools` | GET | 获取工具列表 |
| `/call` | POST | 调用工具 |

### 请求示例

#### 1. 健康检查
```bash
curl http://127.0.0.1:65535/health
```

响应:
```json
{
  "status": "ok",
  "service": "ce-mcp-bridge",
  "port": 65535
}
```

#### 2. 获取工具列表
```bash
curl http://127.0.0.1:65535/tools
```

响应:
```json
{
  "tools": [...],
  "count": 118
}
```

#### 3. 调用工具（智能路由）
```bash
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "task": "analyze this APK"
    }
  }'
```

#### 4. 调用具体工具
```bash
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "dex.decompile",
      "args": {
        "dexPath": "/sdcard/classes.dex",
        "outputDir": "/sdcard/output"
      }
    }
  }'
```

## 🛠️ 可用工具

### 核心工具
- `cemcp` - 统一入口（智能路由）
- `process.list` - 进程列表
- `process.kill` - 终止进程
- `process.start` - 启动进程

### 文件操作
- `fs.read` - 读取文件
- `fs.write` - 写入文件
- `fs.list` - 列出目录
- `fs.delete` - 删除文件
- `fs.copy` - 复制文件
- `fs.move` - 移动文件

### APK/DEX 分析
- `apk.open` - 打开 APK
- `apk.analyze` - 分析 APK
- `dex.decompile` - 反编译 DEX
- `dex.list` - 列出 DEX 类
- `manifest.read` - 读取 AndroidManifest

### 系统工具
- `system.info` - 系统信息
- `system.prop.get` - 获取属性
- `system.logcat` - 日志读取
- `system.input` - 输入事件

### 网络工具
- `net.scan` - 端口扫描
- `net.ping` - Ping 测试
- `net.dns` - DNS 查询
- `net.http` - HTTP 请求

### 审批系统
- `approval.create` - 创建审批
- `approval.approve` - 批准
- `approval.reject` - 拒绝

完整工具列表请查看 `docs/tools-list.md`

## 📖 使用示例

### Python
```python
import requests

# 调用工具
response = requests.post('http://127.0.0.1:65535/call', json={
    'name': 'cemcp',
    'arguments': {
        'action': 'fs.read',
        'args': {'path': '/sdcard/config.txt'}
    }
})

result = response.json()
print(result)
```

### Node.js
```javascript
const axios = require('axios');

async function callTool(name, args) {
  const response = await axios.post('http://127.0.0.1:65535/call', {
    name: name,
    arguments: args
  });
  return response.data;
}

// 使用示例
const result = await callTool('cemcp', {
  action: 'system.info',
  args: {}
});
console.log(result);
```

### Shell
```bash
#!/bin/bash

# 定义函数
call_ce_tool() {
  local name=$1
  local action=$2
  local args=$3
  
  curl -s -X POST "http://127.0.0.1:65535/call" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"$name\",\"arguments\":{\"action\":\"$action\",\"args\":$args}}"
}

# 使用示例
call_ce_tool "cemcp" "fs.list" '{"path":"/sdcard"}'
```

## 🔧 配置选项

### 环境变量

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `CE_NODE_RUNTIME_ROOT` | `/cefiles/runtime/node22` | Node.js 运行时根目录 |
| `CE_TOOLHOST_HTTP_METADATA` | `/cefiles/toolhost/http-fallback.json` | HTTP 元数据路径 |
| `CE_TOOLHOST_UDS_METADATA` | `/cefiles/toolhost/uds-endpoint.json` | UDS 元数据路径 |
| `CE_TOOLHOST_TRANSPORT` | `uds` | 传输方式 (uds/http) |
| `CE_TOOLHOST_CALL_TIMEOUT_MS` | `300000` | 调用超时 (毫秒) |

### 命令行参数

```bash
python3 src/ce-mcp-http-bridge.py [PORT]

# 参数:
#   PORT - 监听端口 (默认：65535)
```

## 🏗️ 架构说明

```
┌─────────────────────────────────────────────────────────┐
│                    客户端 (AI/应用)                       │
└─────────────────────────────────────────────────────────┘
                          │ HTTP
                          ▼
┌─────────────────────────────────────────────────────────┐
│           CE MCP HTTP Bridge (端口 65535)                │
│  - HTTP Server                                          │
│  - JSON-RPC 转换                                         │
│  - 响应缓存                                             │
└─────────────────────────────────────────────────────────┘
                          │ proot + stdio
                          ▼
┌─────────────────────────────────────────────────────────┐
│         ce-toolhost-mcp.cjs (Node.js MCP 桥接)            │
│  - MCP 协议解析                                          │
│  - 工具路由                                             │
│  - 会话管理                                             │
└─────────────────────────────────────────────────────────┘
                          │ UDS/HTTP
                          ▼
┌─────────────────────────────────────────────────────────┐
│              CE ToolHost (118 个工具)                      │
│  - 文件操作 | APK 分析 | 系统工具 | 网络工具              │
└─────────────────────────────────────────────────────────┘
```

## 📝 日志与调试

### 查看日志
```bash
# 实时查看
tail -f bridge.log

# 搜索错误
grep -i error bridge.log
```

### 调试模式
```bash
# 启用详细日志
python3 src/ce-mcp-http-bridge.py 65535 --debug
```

### 常见问题

**Q: 服务启动失败**
```bash
# 检查端口占用
netstat -tlnp | grep 65535

# 检查 proot
which proot

# 检查 Node.js
/data/data/com.cefilemanager.app/files/linux/rootfs/opt/node22/bin/node --version
```

**Q: 工具调用超时**
- 增加 `CE_TOOLHOST_CALL_TIMEOUT_MS` 环境变量
- 检查 CE FileManager 是否运行
- 查看日志文件

**Q: 权限错误**
- 确保设备已 Root
- 检查绑定目录权限
- 以 root 用户运行

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本项目
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 🔗 相关链接

- [CE FileManager](https://github.com/CEFileManager/CEFileManager)
- [MCP Protocol](https://modelcontextprotocol.io/)
- [Termux](https://termux.dev/)

## 👥 作者

- Your Name - [@yourhandle](https://github.com/yourhandle)

## 🙏 致谢

感谢 CE FileManager 团队提供的强大工具集！

---

**Star ⭐ 这个项目如果你也觉得它有用！**
