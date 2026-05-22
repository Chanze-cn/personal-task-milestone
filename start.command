#!/bin/bash
# 项目里程碑页面 - 一键启动脚本
# 双击此文件即可在浏览器中打开页面，并自动读写同目录下的 JSON 文件

set -e

# 切换到脚本所在目录
cd "$(dirname "$0")"

PORT=8910
URL="http://localhost:${PORT}/index.html"

echo "============================================"
echo "  项目里程碑页面 · 本地启动"
echo "  目录: $(pwd)"
echo "  端口: ${PORT}"
echo "  地址: ${URL}"
echo "============================================"
echo ""
echo "提示："
echo "  1) 浏览器会自动打开页面（建议使用 Chrome 或 Edge）"
echo "  2) 首次使用请点击右上角 [📂 绑定 JSON 文件]，选择你要持久化的 .json 文件"
echo "  3) 之后所有编辑都会自动写回该文件"
echo "  4) 停止服务：双击 stop.command 或直接关闭此终端窗口"
echo ""

# 启动前清理：若端口已被占用，先释放（避免双开报 Address already in use）
OLD_PIDS=$(lsof -ti:${PORT} 2>/dev/null || true)
if [ -n "$OLD_PIDS" ]; then
  echo "[INFO] 检测到端口 ${PORT} 已被占用，先终止旧进程..."
  echo "$OLD_PIDS" | xargs kill 2>/dev/null || true
  sleep 1
  STILL=$(lsof -ti:${PORT} 2>/dev/null || true)
  if [ -n "$STILL" ]; then
    echo "$STILL" | xargs kill -9 2>/dev/null || true
    sleep 0.3
  fi
  echo "[OK] 旧进程已清理。"
  echo ""
fi

# 选择可用的 Python（macOS 自带 python3）
if command -v python3 >/dev/null 2>&1; then
  PY=python3
elif command -v python >/dev/null 2>&1; then
  PY=python
else
  echo "[错误] 未找到 python3，请先安装 Python 3"
  read -n 1 -s -r -p "按任意键退出..."
  exit 1
fi

# 后台延迟打开浏览器，等服务起来
( sleep 1 && open "${URL}" ) &

# 启动静态服务器（前台运行，Ctrl+C 或关闭窗口即可停止）
exec "${PY}" -m http.server "${PORT}" --bind 127.0.0.1
