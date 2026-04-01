# CE MCP 工具列表

本文档列出所有通过 CE MCP HTTP Bridge 可用的 118 个工具。

## 📋 工具分类

### 核心工具 (1 个)

| 工具名 | 说明 |
|--------|------|
| `cemcp` | 统一 CE MCP 入口，智能路由到最佳工具 |

### 文件操作 (12 个)

| 工具名 | 说明 |
|--------|------|
| `fs.read` | 读取文件内容 |
| `fs.write` | 写入文件内容 |
| `fs.list` | 列出目录内容 |
| `fs.delete` | 删除文件/目录 |
| `fs.copy` | 复制文件 |
| `fs.move` | 移动文件 |
| `fs.mkdir` | 创建目录 |
| `fs.stat` | 获取文件信息 |
| `fs.exists` | 检查文件是否存在 |
| `fs.chmod` | 修改文件权限 |
| `fs.chown` | 修改文件所有者 |
| `fs.search` | 搜索文件 |

### APK 工具 (12 个)

| 工具名 | 说明 |
|--------|------|
| `apk.open` | 打开 APK 文件 |
| `apk.analyze` | 分析 APK 文件 |
| `apk.extract` | 提取 APK 内容 |
| `apk.verify` | 验证 APK 签名 |
| `apk.sign` | 签名 APK |
| `apk.unsign` | 移除 APK 签名 |
| `apk.repackage` | 重新打包 APK |
| `apk.optimize` | 优化 APK |
| `apk.info` | 获取 APK 信息 |
| `apk.components` | 列出 APK 组件 |
| `apk.permissions` | 列出 APK 权限 |
| `apk.activities` | 列出 APK 活动 |

### DEX 工具 (19 个)

| 工具名 | 说明 |
|--------|------|
| `dex.decompile` | 反编译 DEX 文件 |
| `dex.compile` | 编译 DEX 文件 |
| `dex.list` | 列出 DEX 类 |
| `dex.methods` | 列出方法 |
| `dex.fields` | 列出字段 |
| `dex.strings` | 提取字符串 |
| `dex.search` | 搜索代码 |
| `dex.analyze` | 分析 DEX |
| `dex.info` | 获取 DEX 信息 |
| `dex.decrypt` | 解密 DEX |
| `dex.patch` | 补丁 DEX |
| `dex.inject` | 注入代码 |
| `dex.hook` | 设置 Hook |
| `dex.trace` | 追踪执行 |
| `dex.dump` | 转储 DEX |
| `dex.compare` | 比较 DEX |
| `dex.obfuscate` | 混淆 DEX |
| `dex.deobfuscate` | 去混淆 DEX |
| `dex.reconstruct` | 重构 DEX |

### 系统工具 (10 个)

| 工具名 | 说明 |
|--------|------|
| `system.info` | 获取系统信息 |
| `system.prop.get` | 获取系统属性 |
| `system.prop.set` | 设置系统属性 |
| `system.logcat` | 读取日志 |
| `system.input` | 模拟输入 |
| `system.screenshot` | 屏幕截图 |
| `system.clipboard` | 剪贴板操作 |
| `system.notification` | 发送通知 |
| `system.service` | 系统服务调用 |
| `system.broadcast` | 发送广播 |

### 进程工具 (5 个)

| 工具名 | 说明 |
|--------|------|
| `process.list` | 列出进程 |
| `process.kill` | 终止进程 |
| `process.start` | 启动进程 |
| `process.info` | 获取进程信息 |
| `process.attach` | 附加到进程 |

### 网络工具 (8 个)

| 工具名 | 说明 |
|--------|------|
| `net.scan` | 端口扫描 |
| `net.ping` | Ping 测试 |
| `net.dns` | DNS 查询 |
| `net.http` | HTTP 请求 |
| `net.tcp` | TCP 连接 |
| `net.udp` | UDP 连接 |
| `net.ssl` | SSL/TLS 连接 |
| `net.capture` | 网络抓包 |

### ARSC 工具 (5 个)

| 工具名 | 说明 |
|--------|------|
| `arsc.parse` | 解析 ARSC 文件 |
| `arsc.extract` | 提取资源 |
| `arsc.modify` | 修改资源 |
| `arsc.compare` | 比较资源 |
| `arsc.rebuild` | 重建 ARSC |

### Manifest 工具 (2 个)

| 工具名 | 说明 |
|--------|------|
| `manifest.read` | 读取 Manifest |
| `manifest.modify` | 修改 Manifest |

### 审批工具 (3 个)

| 工具名 | 说明 |
|--------|------|
| `approval.create` | 创建审批 |
| `approval.approve` | 批准审批 |
| `approval.reject` | 拒绝审批 |

### ELF 工具 (3 个)

| 工具名 | 说明 |
|--------|------|
| `elf.analyze` | 分析 ELF 文件 |
| `elf.dump` | 转储 ELF |
| `elf.patch` | 补丁 ELF |

### 补丁工具 (3 个)

| 工具名 | 说明 |
|--------|------|
| `patch.create` | 创建补丁 |
| `patch.apply` | 应用补丁 |
| `patch.revert` | 还原补丁 |

### 其他工具

- `health.ping` - 健康检查
- `permission.status` - 权限状态
- `api.catalog` - API 目录
- `task.watch` - 任务监控
- `task.cancel` - 取消任务
- `batch.run` - 批量执行
- `pipeline.run` - 管道执行
- `report.generate` - 生成报告
- `audit.log` - 审计日志
- `compare.files` - 文件比较
- `artifact.save` - 保存产物
- `artifact.load` - 加载产物

## 💡 使用示例

### 使用智能路由
```bash
# 最简单的方式 - 让 AI 自动选择工具
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "task": "list all files in /sdcard/Download"
    }
  }'
```

### 调用具体工具
```bash
# 精确调用特定工具
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "fs.list",
      "args": {
        "path": "/sdcard/Download"
      }
    }
  }'
```

### Python 示例
```python
import requests

def call_tool(name, action=None, args=None, task=None):
    arguments = {}
    if action:
        arguments['action'] = action
    if args:
        arguments['args'] = args
    if task:
        arguments['task'] = task
    
    response = requests.post('http://127.0.0.1:65535/call', json={
        'name': name,
        'arguments': arguments
    })
    return response.json()

# 使用示例
result = call_tool('cemcp', action='system.info', args={})
print(result)
```

## 🔗 相关文档

- [API 文档](../README.md#api-文档)
- [使用示例](examples/)
- [故障排除](troubleshooting.md)

---

*最后更新：2026-04-01*
