# CE MCP 使用示例

## 📖 基础示例

### 1. 健康检查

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

### 2. 获取工具列表

```bash
curl http://127.0.0.1:65535/tools
```

### 3. 调用工具

```bash
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{"name": "cemcp", "arguments": {"task": "hello"}}'
```

---

## 🔧 实用场景

### 场景 1: 分析 APK 文件

```bash
# 打开并分析 APK
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "apk.analyze",
      "args": {
        "apkPath": "/sdcard/app.apk"
      }
    }
  }'
```

### 场景 2: 读取文件内容

```bash
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "fs.read",
      "args": {
        "path": "/sdcard/config.txt"
      }
    }
  }'
```

### 场景 3: 列出目录

```bash
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "fs.list",
      "args": {
        "path": "/data/local/tmp"
      }
    }
  }'
```

### 场景 4: 获取系统信息

```bash
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "system.info",
      "args": {}
    }
  }'
```

### 场景 5: 进程管理

```bash
# 列出所有进程
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "process.list",
      "args": {}
    }
  }'

# 终止进程
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "process.kill",
      "args": {
        "pid": 12345
      }
    }
  }'
```

### 场景 6: 网络扫描

```bash
# 端口扫描
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "net.scan",
      "args": {
        "host": "192.168.1.1",
        "ports": "1-1000"
      }
    }
  }'

# DNS 查询
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "net.dns",
      "args": {
        "domain": "example.com"
      }
    }
  }'
```

### 场景 7: 反编译 DEX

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

### 场景 8: 读取 AndroidManifest

```bash
curl -X POST http://127.0.0.1:65535/call \
  -H "Content-Type: application/json" \
  -d '{
    "name": "cemcp",
    "arguments": {
      "action": "manifest.read",
      "args": {
        "apkPath": "/sdcard/app.apk"
      }
    }
  }'
```

---

## 💻 编程示例

### Python

```python
#!/usr/bin/env python3
"""
CE MCP HTTP Bridge - Python 客户端示例
"""

import requests
import json

class CEMCPClient:
    def __init__(self, host='127.0.0.1', port=65535):
        self.base_url = f"http://{host}:{port}"
    
    def health(self):
        """健康检查"""
        resp = requests.get(f"{self.base_url}/health")
        return resp.json()
    
    def list_tools(self):
        """获取工具列表"""
        resp = requests.get(f"{self.base_url}/tools")
        return resp.json()
    
    def call(self, name, action=None, args=None, task=None):
        """调用工具"""
        arguments = {}
        if action:
            arguments['action'] = action
        if args:
            arguments['args'] = args
        if task:
            arguments['task'] = task
        
        resp = requests.post(
            f"{self.base_url}/call",
            json={'name': name, 'arguments': arguments}
        )
        return resp.json()
    
    # 便捷方法
    def fs_list(self, path):
        return self.call('cemcp', action='fs.list', args={'path': path})
    
    def fs_read(self, path):
        return self.call('cemcp', action='fs.read', args={'path': path})
    
    def system_info(self):
        return self.call('cemcp', action='system.info', args={})
    
    def process_list(self):
        return self.call('cemcp', action='process.list', args={})
    
    def apk_analyze(self, apk_path):
        return self.call('cemcp', action='apk.analyze', args={'apkPath': apk_path})

# 使用示例
if __name__ == '__main__':
    client = CEMCPClient()
    
    # 健康检查
    print("健康检查:", client.health())
    
    # 获取系统信息
    print("系统信息:", client.system_info())
    
    # 列出目录
    print("目录列表:", client.fs_list('/sdcard'))
    
    # 分析 APK
    # print("APK 分析:", client.apk_analyze('/sdcard/app.apk'))
```

### Node.js

```javascript
/**
 * CE MCP HTTP Bridge - Node.js 客户端示例
 */

const axios = require('axios');

class CEMCPClient {
  constructor(host = '127.0.0.1', port = 65535) {
    this.baseURL = `http://${host}:${port}`;
  }

  async health() {
    const resp = await axios.get(`${this.baseURL}/health`);
    return resp.data;
  }

  async listTools() {
    const resp = await axios.get(`${this.baseURL}/tools`);
    return resp.data;
  }

  async call(name, { action, args, task } = {}) {
    const argumentsObj = {};
    if (action) argumentsObj.action = action;
    if (args) argumentsObj.args = args;
    if (task) argumentsObj.task = task;

    const resp = await axios.post(`${this.baseURL}/call`, {
      name,
      arguments: argumentsObj
    });
    return resp.data;
  }

  // 便捷方法
  async fsList(path) {
    return this.call('cemcp', { action: 'fs.list', args: { path } });
  }

  async fsRead(path) {
    return this.call('cemcp', { action: 'fs.read', args: { path } });
  }

  async systemInfo() {
    return this.call('cemcp', { action: 'system.info', args: {} });
  }

  async processList() {
    return this.call('cemcp', { action: 'process.list', args: {} });
  }

  async apkAnalyze(apkPath) {
    return this.call('cemcp', { action: 'apk.analyze', args: { apkPath } });
  }
}

// 使用示例
(async () => {
  const client = new CEMCPClient();

  console.log('健康检查:', await client.health());
  console.log('系统信息:', await client.systemInfo());
  console.log('目录列表:', await client.fsList('/sdcard'));
})();
```

### Shell 脚本

```bash
#!/bin/bash
# CE MCP HTTP Bridge - Shell 客户端示例

CE_MCP_HOST="127.0.0.1"
CE_MCP_PORT="65535"
CE_MCP_URL="http://${CE_MCP_HOST}:${CE_MCP_PORT}"

# 调用工具函数
call_tool() {
  local name="$1"
  local action="$2"
  local args="$3"
  
  local data="{\"name\":\"$name\""
  if [ -n "$action" ] || [ -n "$args" ]; then
    data="$data,\"arguments\":{"
    if [ -n "$action" ]; then
      data="$data\"action\":\"$action\""
      if [ -n "$args" ]; then
        data="$data,"
      fi
    fi
    if [ -n "$args" ]; then
      data="$data\"args\":$args"
    fi
    data="$data}"
  fi
  data="$data}"
  
  curl -s -X POST "$CE_MCP_URL/call" \
    -H "Content-Type: application/json" \
    -d "$data"
}

# 便捷函数
fs_list() {
  call_tool "cemcp" "fs.list" "{\"path\":\"$1\"}"
}

fs_read() {
  call_tool "cemcp" "fs.read" "{\"path\":\"$1\"}"
}

system_info() {
  call_tool "cemcp" "system.info" "{}"
}

process_list() {
  call_tool "cemcp" "process.list" "{}"
}

# 使用示例
echo "=== 健康检查 ==="
curl -s "$CE_MCP_URL/health" | python3 -m json.tool

echo -e "\n=== 系统信息 ==="
system_info | python3 -m json.tool

echo -e "\n=== 目录列表 ==="
fs_list "/sdcard" | python3 -m json.tool
```

---

## 🤖 AI 集成示例

### Claude 调用示例

当 Claude 需要调用 CE 工具时，可以这样配置：

```json
{
  "mcpServers": {
    "ce-mcp": {
      "command": "curl",
      "args": [
        "-X", "POST",
        "http://127.0.0.1:65535/call",
        "-H", "Content-Type: application/json",
        "-d", "{\"name\": \"cemcp\", \"arguments\": {\"task\": \"{{task}}\"}}"
      ]
    }
  }
}
```

---

*更多示例请查看项目仓库*
