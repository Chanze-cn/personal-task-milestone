#!/bin/bash
# 项目里程碑页面 - 一键停止脚本
# 双击此文件即可停止本地服务（占用 8910 端口的进程）

cd "$(dirname "$0")"

PORT=8910

echo "============================================"
echo "  项目里程碑页面 · 停止本地服务"
echo "  端口: ${PORT}"
echo "============================================"
echo ""

# 找到占用该端口的进程
PIDS=$(lsof -ti:${PORT} 2>/dev/null || true)

if [ -z "$PIDS" ]; then
  echo "[INFO] 端口 ${PORT} 上没有正在运行的服务，无需停止。"
else
  echo "[INFO] 检测到以下进程正在占用端口 ${PORT}："
  # shellcheck disable=SC2086
  ps -p ${PIDS} -o pid,command 2>/dev/null || echo "  PID: ${PIDS}"
  echo ""
  echo "[INFO] 正在终止..."

  # 先尝试温和终止
  echo "$PIDS" | xargs kill 2>/dev/null || true
  sleep 1

  # 仍未退出则强制终止
  STILL=$(lsof -ti:${PORT} 2>/dev/null || true)
  if [ -n "$STILL" ]; then
    echo "$STILL" | xargs kill -9 2>/dev/null || true
    sleep 0.3
  fi

  # 最终校验
  FINAL=$(lsof -ti:${PORT} 2>/dev/null || true)
  if [ -z "$FINAL" ]; then
    echo "[OK] 服务已停止，端口 ${PORT} 已释放。"
  else
    echo "[WARN] 仍有进程未能退出: ${FINAL}，请手动检查。"
  fi
fi

echo ""
echo "（窗口将在 3 秒后自动关闭）"
sleep 3
