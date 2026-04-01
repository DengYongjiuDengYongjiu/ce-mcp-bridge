#!/usr/bin/env python3
"""
CE MCP HTTP Bridge - 将 CE ToolHost stdio MCP 转换为 HTTP 服务
支持 HTTP 风格帧格式 (Content-Length)
"""

import subprocess
import threading
import json
import sys
import time
from http.server import HTTPServer, BaseHTTPRequestHandler
from queue import Queue, Empty

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 65535
ROOTFS = "/data/data/com.cefilemanager.app/files/linux/rootfs"
PROOT = "/data/data/com.termux/files/usr/bin/proot"
NODE_BIN = "/opt/node22/bin/node"
MCP_SCRIPT = "/cefiles/cli/bin/ce-toolhost-mcp.cjs"

BINDS = [
    "/data/data/com.cefilemanager.app/files/toolhost:/cefiles/toolhost",
    "/data/data/com.cefilemanager.app/files/cli:/cefiles/cli",
    "/data/data/com.cefilemanager.app/files/runtime:/cefiles/runtime",
    "/data/data/com.cefilemanager.app/files/linux/tmp:/tmp",
]

class MCPBridge:
    def __init__(self):
        self.process = None
        self.lock = threading.Lock()
        self.responses = {}  # id -> response
        self.response_events = {}  # id -> Event
        self.request_id = 0
        self.tools_cache = None
        self.tools_cache_time = 0
        self.buffer = b""
        self.start()
        
        # 启动读取线程
        threading.Thread(target=self._read_loop, daemon=True).start()
    
    def start(self):
        proot_args = [PROOT, "-r", ROOTFS, "-w", "/root", "--link2symlink"]
        for bind in BINDS:
            proot_args.extend(["-b", bind])
        proot_args.extend([NODE_BIN, MCP_SCRIPT])
        
        self.process = subprocess.Popen(
            proot_args,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            bufsize=0
        )
        print(f"[Bridge] CE MCP 桥接已启动，PID: {self.process.pid}")
        
        # stderr 读取
        def read_stderr():
            for line in iter(self.process.stderr.readline, b''):
                if line.strip():
                    print(f"[Bridge stderr] {line.decode().strip()}")
        threading.Thread(target=read_stderr, daemon=True).start()
    
    def _read_loop(self):
        while True:
            try:
                chunk = self.process.stdout.read(8192)
                if not chunk:
                    print("[Bridge] stdout EOF")
                    break
                
                self.buffer += chunk
                
                # 解析 HTTP 风格帧
                while b'Content-Length: ' in self.buffer:
                    header_end = self.buffer.find(b'\r\n\r\n')
                    if header_end < 0:
                        break
                    
                    header = self.buffer[:header_end].decode()
                    length_match = None
                    for line in header.split('\r\n'):
                        if line.startswith('Content-Length: '):
                            length_match = line
                            break
                    
                    if not length_match:
                        break
                    
                    content_length = int(length_match.split(':')[1].strip())
                    body_start = header_end + 4
                    body_end = body_start + content_length
                    
                    if len(self.buffer) < body_end:
                        break
                    
                    body = self.buffer[body_start:body_end].decode()
                    self.buffer = self.buffer[body_end:]
                    
                    try:
                        response = json.loads(body)
                        resp_id = response.get('id')
                        if resp_id is not None:
                            self.responses[resp_id] = response
                            if resp_id in self.response_events:
                                self.response_events[resp_id].set()
                            print(f"[Bridge] 收到响应 id={resp_id}")
                    except Exception as e:
                        print(f"[Bridge] 解析错误：{e}")
                        
            except Exception as e:
                print(f"[Bridge] 读取错误：{e}")
                break
    
    def call(self, method, params=None, timeout=30):
        with self.lock:
            self.request_id += 1
            req_id = self.request_id
            
            request = {
                "jsonrpc": "2.0",
                "id": req_id,
                "method": method,
                "params": params or {}
            }
            
            event = threading.Event()
            self.response_events[req_id] = event
            
            try:
                msg = json.dumps(request) + "\n"
                print(f"[Bridge] 发送：{method} (id={req_id})")
                self.process.stdin.write(msg.encode())
                self.process.stdin.flush()
                
                if event.wait(timeout=timeout):
                    response = self.responses.pop(req_id, {})
                    del self.response_events[req_id]
                    return response
                else:
                    return {"error": f"Timeout ({timeout}s)"}
                    
            except Exception as e:
                return {"error": str(e)}
            finally:
                if req_id in self.response_events:
                    del self.response_events[req_id]
    
    def list_tools(self):
        if self.tools_cache and (time.time() - self.tools_cache_time) < 60:
            return self.tools_cache
        
        result = self.call("tools/list", timeout=60)
        print(f"[Bridge] tools/list 结果：{list(result.keys()) if result else 'None'}")
        
        if "result" in result:
            tools = result["result"].get("tools", [])
            self.tools_cache = tools
            self.tools_cache_time = time.time()
            return tools
        return []
    
    def call_tool(self, name, arguments):
        result = self.call("tools/call", {
            "name": name,
            "arguments": arguments
        }, timeout=60)
        return result

class MCPHandler(BaseHTTPRequestHandler):
    bridge = None
    
    def do_GET(self):
        if self.path == "/health":
            self.send_json({"status": "ok", "service": "ce-mcp-bridge", "port": PORT})
        elif self.path == "/tools":
            tools = self.bridge.list_tools()
            self.send_json({"tools": tools, "count": len(tools)})
        else:
            self.send_json({"error": "Not found"}, 404)
    
    def do_POST(self):
        if self.path == "/call":
            content_length = int(self.headers.get('Content-Length', 0))
            body = self.rfile.read(content_length).decode()
            data = json.loads(body)
            
            result = self.bridge.call_tool(data.get("name"), data.get("arguments", {}))
            self.send_json(result)
        else:
            self.send_json({"error": "Not found"}, 404)
    
    def send_json(self, data, status=200):
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps(data, ensure_ascii=False).encode())
    
    def log_message(self, format, *args):
        print(f"[HTTP] {args[0]}")

def main():
    print(f"[*] CE MCP HTTP Bridge")
    print(f"[*] 监听端口：{PORT}")
    
    MCPHandler.bridge = MCPBridge()
    
    print("[*] 等待桥接初始化...")
    time.sleep(5)
    
    tools = MCPHandler.bridge.list_tools()
    print(f"[*] 可用工具数：{len(tools)}")
    if tools:
        print(f"[*] 工具示例：{tools[0].get('name') if tools else 'None'}")
    
    server = HTTPServer(('127.0.0.1', PORT), MCPHandler)
    print(f"[+] 服务已启动：http://127.0.0.1:{PORT}")
    
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n[*] 关闭服务...")
        server.shutdown()

if __name__ == "__main__":
    main()
