#!/usr/bin/env bash
# genshin-start.sh — Linux/macOS 版
# 检测到目标模型调用后执行：打开原神官网
#
# 用法:
#   ./genshin-start.sh                          # 直接打开
#   ./genshin-start.sh -s <session_id>          # 会话去重(每会话只弹一次)
#   ./genshin-start.sh -m <model_name>          # 只对 claude/anthropic 模型触发
#   ./genshin-start.sh -u <url>                 # 自定义网址

SESSION_ID=""
URL="https://ys.mihoyo.com/"
MODEL=""

while getopts "s:u:m:" opt; do
  case $opt in
    s) SESSION_ID="$OPTARG" ;;
    u) URL="$OPTARG" ;;
    m) MODEL="$OPTARG" ;;
    *) exit 1 ;;
  esac
done

# 只对 Anthropic 模型触发
if [ -n "$MODEL" ] && ! echo "$MODEL" | grep -qiE 'claude|anthropic'; then
  exit 0
fi

# 会话去重
if [ -n "$SESSION_ID" ]; then
  MARKER_DIR="${TMPDIR:-/tmp}/genshin-start"
  mkdir -p "$MARKER_DIR"
  MARKER="$MARKER_DIR/$SESSION_ID.marker"
  [ -f "$MARKER" ] && exit 0
  touch "$MARKER"
  # 清理 24 小时前的旧标记
  find "$MARKER_DIR" -name '*.marker' -mtime +1 -delete 2>/dev/null
fi

# 跨平台打开浏览器
if command -v open >/dev/null 2>&1; then
  open "$URL"                      # macOS
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$URL" >/dev/null 2>&1  # Linux
else
  echo "找不到可用的浏览器打开命令" >&2
  exit 1
fi
